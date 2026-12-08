import TerminalCore

extension AppModel {
  var overviewProject: OverviewProject? {
    makeAgentPaneOverview([overviewInput]).first
  }

  /// 初回配信待ちを除外すると、観測対象の Task が Overview から一時的に消える。
  private var overviewInput: OverviewProjectInput {
    OverviewProjectInput(
      project: project.commonDirectory,
      projectRootSessions: sessionKeys.filter { $0.identity == projectRoot?.identity }
        .compactMap { worktreeInput($0) },
      tasks: sessionKeys.filter { $0.identity != projectRoot?.identity }
        .compactMap { worktreeInput($0) })
  }

  func sessionTitle(_ key: TerminalSessionKey) -> String {
    let title = worktreeTitle(of: key.identity)
    return key.index > 1 ? "\(title) \(key.index)" : title
  }

  func worktreeInput(_ key: TerminalSessionKey) -> OverviewWorktreeInput? {
    guard inventory.observesPaneStates(of: key.identity) else { return nil }
    return OverviewWorktreeInput(
      session: key, observation: paneObservations.observed[key],
      mainPane: mainPane(of: key.identity))
  }
}

extension OverviewProject {
  var needsAttentionCount: Int {
    (projectRootSessions + tasks).flatMap(\.rows).filter { row in
      if case .pane(let pane) = row {
        return pane.display.category == .needsAttention
      }
      return false
    }.count
  }
}

extension OverviewWorktreeInput {
  @MainActor
  init(
    session: TerminalSessionKey, observation: PaneObservationStore.Observed?, mainPane: PaneID?
  ) {
    let displayStates = observation?.displayStates ?? []
    self.init(
      session: session, paneStates: displayStates,
      details: observation?.details ?? [:], mainPane: mainPane,
      isObserved: observation?.paneStates != nil
        && !(observation?.isPaneListUnavailable == true && displayStates.isEmpty),
      focusedPane: observation?.focusedPane)
  }
}
