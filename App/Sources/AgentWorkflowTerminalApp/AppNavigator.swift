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

  private var lastUsedWindowID: ProjectWindowID? {
    guard let projects = projectWindows.projects else { return nil }
    return projects.didLoad ? projects.lastUsedWindowID : .pending
  }

  func presentLastUsedWindow() {
    guard let id = lastUsedWindowID else { return }
    presentProjectWindow(id)
  }

  func presentProjectWindow(
    _ id: ProjectWindowID, using action: OpenWindowAction? = nil,
    ignoringOtherApps: Bool = false
  ) {
    // アクティブ中は、表示中でもこの呼び出しで全ウィンドウが他のアプリより前に出る (macOS 27.0.1 で実測、#1039)。
    if NSApp.isHidden {
      NSApp.unhideWithoutActivation()
    }
    if let window = projectWindows.window(for: id) {
      if window.isMiniaturized {
        window.deminiaturize(nil)
      }
      window.makeKeyAndOrderFront(nil)
    } else {
      (action ?? openWindow)?(id: ProjectWindowLedger.sceneID, value: id)
    }
    if ignoringOtherApps {
      // 他のアプリが前面にいると activate() では拒まれることがある。
      NSApp.activate(ignoringOtherApps: true)
    } else {
      NSApp.activate()
    }
  }

  func toggleFromGlobalHotKey(selected model: AppModel?) {
    if NSApp.isActive, let main = NSApp.mainWindow, projectWindows.contains(main),
      main.isVisible, !main.isMiniaturized, main.isOnActiveSpace
    {
      NSApp.hide(nil)
    } else {
      bringToFront(selected: model)
    }
  }

  private func bringToFront(selected model: AppModel?) {
    guard let id = lastUsedWindowID else { return }
    let window = projectWindows.window(for: id)
    if let window, !window.styleMask.contains(.fullScreen) {
      window.collectionBehavior.insert(.moveToActiveSpace)
      // ⌘Tab や Dock の動きを変えないため戻すが、同じ runloop では window server に届く前に戻り、移動が効かないことがある (設計書 §5.4)。
      Task { @MainActor [weak window] in
        try? await Task.sleep(for: .seconds(0.5))
        window?.collectionBehavior.remove(.moveToActiveSpace)
      }
    }
    presentProjectWindow(id, ignoringOtherApps: true)
    model?.paneObservations.requestTerminalFocus()
  }

  /// `pane` が `nil` ならセッションまで。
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
    // tmux の応答を待った後に要求すると、その間にユーザーが移ったフォーカスを奪い返す。
    model.paneObservations.requestTerminalFocus()
    guard let pane, let error = await model.paneObservations.reveal(pane) else { return nil }
    return PaneRevealFailure(pane: pane, error: error)
  }

  func showOverview(in id: ProjectWindowID, notice: String?) {
    overviewNotice = notice
    showOverviewSidebar(in: id)
  }

  private func showOverviewSidebar(in id: ProjectWindowID) {
    UserDefaults.standard.set(true, forKey: OverviewSidebarPreferences.isOpenKey(for: id))
    presentProjectWindow(id)
  }

  func toggleOverviewSidebar(
    openWindow: OpenWindowAction, defaults: UserDefaults = .standard
  ) {
    guard let id = lastUsedWindowID else { return }
    let key = OverviewSidebarPreferences.isOpenKey(for: id)
    // 閉じたウィンドウを開き直すときは、保存値によらずサイドバーを開いた状態で出す。
    let isOpen =
      projectWindows.window(for: id) != nil
      && (defaults.object(forKey: key) as? Bool ?? OverviewSidebarPreferences.defaultIsOpen)
    defaults.set(!isOpen, forKey: key)
    presentProjectWindow(id, using: openWindow)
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
