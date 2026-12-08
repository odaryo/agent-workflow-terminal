import AppKit
import Foundation
import TerminalCore

/// 登録済みの全 Project の pane 観測から Mac のローカル通知を出し、開いた通知を対象へ
/// 移す (設計書 §11.2)。アプリに1つ。
///
/// 判定は `PaneNotificationPlanner` に任せ、ここは入力の中継・文面・抑止・deep link だけを持つ。
@MainActor
final class PaneNotifier {
  static let goneNotice = "通知元は既に終了しています。"

  private var planner = PaneNotificationPlanner()
  private var poster: UserNotificationPoster?
  private let navigator: AppNavigator
  private weak var projects: ProjectsModel?
  private var deadline: Task<Void, Never>?
  private let clock = ContinuousClock()

  /// bundle の外では `nil` (通知を無効にして起動する。`UserNotificationPoster.make`)。
  static func make(navigator: AppNavigator) -> PaneNotifier? {
    let notifier = PaneNotifier(navigator: navigator)
    guard
      let poster = UserNotificationPoster.make(open: { [weak notifier] target in
        await notifier?.open(target)
      })
    else { return nil }
    notifier.poster = poster
    return notifier
  }

  private init(navigator: AppNavigator) {
    self.navigator = navigator
  }

  func attach(_ projects: ProjectsModel) {
    self.projects = projects
  }

  // MARK: - PaneObservationStore からの入力

  func observationStarted(_ session: TerminalSessionKey) {
    planner.startObserving(session, at: clock.now)
    deliver([])
  }

  func observationStopped(_ session: TerminalSessionKey) {
    planner.stopObserving(session)
    deliver([])
  }

  func statesObserved(_ snapshot: WorktreePaneAgentStates, in session: TerminalSessionKey) {
    refreshSettings()
    deliver(planner.observeStates(snapshot, in: session, at: clock.now))
  }

  /// `displays` はその session の全 pane の完了表示。`undetermined` は Agent プロセスを
  /// 特定できなかったか完了の変数を読めなかった pane。
  func completionsObserved(
    _ displays: [PaneID: PaneTaskCompletionDisplay], undetermined: Set<PaneID>,
    in session: TerminalSessionKey
  ) {
    refreshSettings()
    deliver(
      planner.observeCompletions(
        displays, undetermined: undetermined, in: session, at: clock.now))
  }

  // MARK: - 出す

  private func refreshSettings() {
    planner.settings = NotificationPreferences.current()
  }

  /// Project の一覧と、各 Project の初回の worktree 検出が終わるまでは起動直後のまとめ通知を
  /// 待たせる。初回の検出が失敗した Project (`message`) は待たない。
  private var isSummaryGateOpen: Bool {
    guard let projects, projects.didLoad else { return false }
    return projects.availableModels.allSatisfy { $0.didCompleteInitialScan || $0.message != nil }
  }

  private func deliver(_ notifications: [PaneNotification]) {
    let now = clock.now
    let all = notifications + planner.setSummaryGate(isOpen: isSummaryGateOpen, at: now)
    let showing = showingSession
    for notification in all where !notification.isSuppressed(whileShowing: showing) {
      if let content = content(for: notification) {
        poster?.post(content)
      }
    }
    schedule()
  }

  /// 設定画面が key の間も、最後に使った Project ウィンドウのセッションを抑止する (設計書 §11.2)。
  private var showingSession: TerminalSessionKey? {
    guard NSApp.isActive else { return nil }
    return projects?.selectedModel?.displayedSession
  }

  private func schedule() {
    deadline?.cancel()
    deadline = planner.nextDeadline.map { instant in
      Task { [weak self, clock] in
        do {
          try await clock.sleep(until: instant)
        } catch {
          return
        }
        guard let self else { return }
        self.deliver(self.planner.advance(to: instant))
      }
    }
  }

  private func content(for notification: PaneNotification) -> PaneNotificationContent? {
    switch notification {
    case .attentionSummary(let count):
      return .summary(count: count)
    case .pane(let event):
      guard let model = model(containing: event.worktree) else { return nil }
      let observed = model.paneObservations.observed[event.session]
      let detail = observed?.details[event.paneID]
      let subject = PaneNotificationContent.Subject(
        projectName: projects?.registry.project(model.project.commonDirectory)?.presentedName
          ?? model.project.displayName,
        taskName: model.worktreeTitle(of: event.worktree),
        paneName: paneShortName(
          paneID: event.paneID, isMain: model.mainPane(of: event.worktree) == event.paneID,
          location: detail?.location),
        status: detail?.status,
        target: .pane(
          project: model.project.commonDirectory, session: event.session, pane: event.paneID))
      return .pane(
        kind: event.kind, subject: subject,
        unknownMinutes: Int(planner.settings.unknownThreshold.components.seconds / 60))
    }
  }

  private func model(containing worktree: WorktreeIdentity) -> AppModel? {
    projects?.availableModels.first { model in
      model.projectRoot?.identity == worktree
        || model.worktrees.contains { $0.identity == worktree }
    }
  }

  // MARK: - 開く

  /// §11.2 の表のとおり対象 pane まで移る。Question overlay (§11.1) は未実装なので、Question も
  /// pane まで。元の session に pane が無ければ、観測対象の他 session に一意に見つかる場合だけ
  /// 移動先を開く。それ以外は元のセッションを、worktree も無ければ Overview を開き、終了を知らせる。
  ///
  /// 元の session に pane が残っている間は追跡しない。移動の直後は元の観測が古いまま残り、
  /// 観測からは新旧を区別できないため (Issue #537)。複数の session に見える候補 (link-window など)
  /// からは、推測で選ばない。
  func open(_ target: NotificationTarget) async {
    guard let projects else { return }
    let lastUsed = projects.didLoad ? projects.lastUsedWindowID : .pending
    switch target {
    case .overview:
      let destination = overviewNotificationWindow(
        visible: projects.visibleProjectWindows.map(\.id), lastUsed: lastUsed
      ) { id in
        projects.availableModels(in: id).contains { model in
          (model.overviewProject?.needsAttentionCount ?? 0) > 0
        }
      }
      navigator.showOverview(in: destination, notice: nil)
    case .pane(let project, let session, let pane):
      let worktree = session.identity
      let model = projects.availableModels.first { $0.project.commonDirectory == project }
      guard let model, model.inventory.observesPaneStates(of: worktree) else {
        let owner = model.flatMap { projects.registry.window(of: $0.project.commonDirectory) }
        navigator.showOverview(in: owner ?? lastUsed, notice: Self.goneNotice)
        return
      }
      let observed = model.paneObservations.observed[session]
      let paneExists =
        observed?.details[pane] != nil
        || observed?.latestPaneStates?.contains { $0.id == pane } == true
      let destination =
        paneExists
        ? session
        : Self.session(
          containing: pane, in: model.paneObservations.observed, excluding: session,
          inventory: model.inventory)
      if let destination {
        switch await navigator.reveal(
          model, worktree: destination.identity, session: destination, pane: pane, in: projects)
        {
        case .paneGone: projects.showWarning(Self.goneNotice)
        case let failure?: projects.showWarning(failure.description)
        case nil: break
        }
      } else {
        _ = await navigator.reveal(
          model, worktree: worktree, session: session, pane: nil, in: projects)
        projects.showWarning(Self.goneNotice)
      }
    }
  }

  static func session(
    containing pane: PaneID, in observed: [TerminalSessionKey: PaneObservationStore.Observed],
    excluding source: TerminalSessionKey, inventory: WorktreeInventory
  ) -> TerminalSessionKey? {
    var destination: TerminalSessionKey?
    for (session, observation) in observed
    where session != source && inventory.observesPaneStates(of: session.identity) {
      guard
        observation.details[pane] != nil
          || observation.latestPaneStates?.contains(where: { $0.id == pane }) == true
      else { continue }
      guard destination == nil else { return nil }
      destination = session
    }
    return destination
  }
}

func overviewNotificationWindow(
  visible: [ProjectWindowID], lastUsed: ProjectWindowID, hasAttention: (ProjectWindowID) -> Bool
) -> ProjectWindowID {
  visible.first(where: hasAttention) ?? lastUsed
}
