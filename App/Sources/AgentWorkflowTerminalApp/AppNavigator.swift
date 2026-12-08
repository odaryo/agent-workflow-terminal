import Adapters
import AppKit
import SwiftUI
import TerminalCore

/// Overview の行の選択 (§13) と通知の deep link (§11.2) が共用する移動。
@MainActor
final class AppNavigator: ObservableObject {
  /// Overview の上に出す一行。
  @Published var overviewNotice: String?
  /// `openWindow` は View の environment からしか取れないので、window の root view が入れる。
  /// 通知を開いた経路 (`UNUserNotificationCenterDelegate`) には View が無い。
  var openWindow: OpenWindowAction?
  let projectWindows = ProjectWindowLedger()

  private var mainWindowID: ProjectWindowID? {
    guard let projects = projectWindows.projects else { return nil }
    return projects.didLoad ? projects.lastUsedWindowID : .pending
  }

  private var mainWindow: NSWindow? {
    guard let id = mainWindowID else { return nil }
    return projectWindows.window(for: id)
  }

  private func openLastUsedWindow(using action: OpenWindowAction? = nil) {
    guard let id = mainWindowID else { return }
    (action ?? openWindow)?(id: ProjectWindowLedger.sceneID, value: id)
  }

  func presentLastUsedWindow() {
    guard let id = mainWindowID else { return }
    presentProjectWindow(id)
  }

  func presentProjectWindow(_ id: ProjectWindowID) {
    NSApp.unhideWithoutActivation()
    if let window = projectWindows.window(for: id) {
      if window.isMiniaturized {
        window.deminiaturize(nil)
      }
      window.makeKeyAndOrderFront(nil)
    } else {
      openWindow?(id: ProjectWindowLedger.sceneID, value: id)
    }
    NSApp.activate()
  }

  var isMainWindowOpen: Bool {
    guard let mainWindow else { return false }
    return mainWindow.isVisible || mainWindow.isMiniaturized
  }

  func toggleFromGlobalHotKey(selected model: AppModel?) {
    if NSApp.isActive, let mainWindow,
      mainWindow.isVisible, !mainWindow.isMiniaturized,
      mainWindow.isOnActiveSpace, mainWindow.isMainWindow
    {
      NSApp.hide(nil)
    } else {
      bringToFront(selected: model)
    }
  }

  func bringToFront(selected model: AppModel?) {
    NSApp.unhideWithoutActivation()
    if let mainWindow, !mainWindow.styleMask.contains(.fullScreen) {
      mainWindow.collectionBehavior.insert(.moveToActiveSpace)
    }
    if mainWindow?.isMiniaturized == true {
      mainWindow?.deminiaturize(nil)
    }
    if !isMainWindowOpen {
      openLastUsedWindow()
    }
    mainWindow?.makeKeyAndOrderFront(nil)
    // 他のアプリが前面にいると activate() では拒まれることがある。
    NSApp.activate(ignoringOtherApps: true)
    model?.paneObservations.requestTerminalFocus()
    if let window = mainWindow, !window.styleMask.contains(.fullScreen) {
      // ⌘Tab や Dock の動きを変えないため戻すが、同じ runloop では window server に届く前に戻り、移動が効かないことがある (設計書 §5.4)。
      Task { @MainActor [weak window] in
        try? await Task.sleep(for: .seconds(0.5))
        window?.collectionBehavior.remove(.moveToActiveSpace)
      }
    }
  }

  /// Project → セッション → tmux の window と pane → メイン window の端末、の順に移す。`pane` が `nil`
  /// ならセッションまで。
  ///
  /// - Returns: pane へ移れなかった理由。セッションの選択は失敗しても済んでいる。
  func reveal(
    _ model: AppModel, worktree: WorktreeIdentity, session: TerminalSessionKey? = nil,
    pane: PaneID?, in projects: ProjectsModel
  ) async -> PaneRevealFailure? {
    projects.select(model.project.commonDirectory)
    if let session, model.sessionKeys.contains(session) {
      model.select(session)
    } else if model.projectRoot?.identity == worktree {
      model.selectProjectRoot()
    } else if let task = model.worktrees.first(where: { $0.identity == worktree }) {
      model.select(task)
    }
    var failure: PaneRevealFailure?
    if let pane, let error = await model.paneObservations.reveal(pane) {
      failure = PaneRevealFailure(pane: pane, error: error)
    }
    model.paneObservations.requestTerminalFocus()
    return failure
  }

  func showOverview(notice: String?) {
    overviewNotice = notice
    showOverviewSidebar()
  }

  func showOverviewSidebar(defaults: UserDefaults = .standard) {
    defaults.set(true, forKey: overviewSidebarIsOpenKey)
    presentLastUsedWindow()
  }

  /// メイン window が閉じていれば開いて、サイドバーを開いた状態にする。
  func toggleOverviewSidebar(
    openWindow: OpenWindowAction, defaults: UserDefaults = .standard
  ) {
    let key = overviewSidebarIsOpenKey
    if isMainWindowOpen {
      let isOpen =
        defaults.object(forKey: key) as? Bool
        ?? OverviewSidebarPreferences.defaultIsOpen
      defaults.set(!isOpen, forKey: key)
    } else {
      defaults.set(true, forKey: key)
    }
    openLastUsedWindow(using: openWindow)
    NSApp.activate()
  }

  private var overviewSidebarIsOpenKey: String {
    OverviewSidebarPreferences.isOpenKey(for: projectWindows.projects?.lastUsedWindowID ?? .initial)
  }
}

/// 観測は約2秒遅れるので、観測に残っている pane でも移動の時点で消えていることがある (Issue #402)。
enum PaneRevealFailure: Equatable, CustomStringConvertible {
  case paneGone(PaneID)
  case failed(PaneID, String)

  init(pane: PaneID, error: TmuxPaneOperationError) {
    if case .paneNotFound = error {
      self = .paneGone(pane)
    } else {
      self = .failed(pane, String(describing: error))
    }
  }

  var description: String {
    switch self {
    case .paneGone(let pane): "pane \(pane.rawValue) は既に終了しています。"
    case .failed(let pane, let error): "pane \(pane.rawValue) へ移動できません: \(error)"
    }
  }
}
