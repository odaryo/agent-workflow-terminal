import TerminalCore
import Testing

@Suite("Project のウィンドウ所属と操作 (設計書 §5.5 / §13 / §16.1)")
struct ProjectWindowTests {
  private let second = ProjectWindowID(rawValue: "second")
  private let third = ProjectWindowID(rawValue: "third")
  private let unknown = ProjectWindowID(rawValue: "unknown")

  private func project(_ name: String) throws -> RegisteredProject {
    RegisteredProject(
      commonDirectory: try #require(WorktreeIdentity(rawValue: "/\(name)/.git")),
      directory: "/\(name)"
    )
  }

  private func registry(_ projects: [RegisteredProject]) -> ProjectRegistry {
    var registry = ProjectRegistry()
    for project in projects {
      registry.register(project)
    }
    return registry
  }

  private func membership(
    _ id: ProjectWindowID, _ projects: [RegisteredProject], _ selection: RegisteredProject
  ) -> PersistedProjectWindow {
    PersistedProjectWindow(
      id: id, projects: projects.map(\.commonDirectory), selection: selection.commonDirectory)
  }

  private func restored(
    _ projects: [RegisteredProject], _ windows: PersistedProjectWindow...
  ) -> ProjectRegistry {
    ProjectRegistry(
      restoring: PersistedProjectRegistry(
        projects: projects.map(PersistedRegisteredProject.init), selection: nil, windows: windows)
    )
  }

  @Test("空の registry にも initial があり、未知の ID と Project は見つからない")
  func emptyRegistryAndUnknownLookups() throws {
    let registry = ProjectRegistry()
    let missing = try project("missing").commonDirectory

    #expect(ProjectWindowID.initial.rawValue == "initial")
    #expect(registry.windows.map(\.id) == [.initial])
    #expect(registry.window(.initial)?.selection == nil)
    #expect(registry.window(unknown) == nil)
    #expect(registry.window(of: missing) == nil)
    #expect(registry.projects(in: unknown).isEmpty)
    #expect(registry.visibleWindows { _ in true } == registry.windows)
  }

  @Test("切り出すと所属を移し、移動元は選べる先頭、移動先は移した Project を選ぶ")
  func detachSelectsMovedProjectAndRepairsSourceSelection() throws {
    let offline = try project("offline")
    let first = try project("first")
    let last = try project("last")
    let moved = try project("moved")
    let projects = [offline, first, last, moved]
    var registry = self.registry(projects)
    let selectable: (WorktreeIdentity) -> Bool = { $0 != offline.commonDirectory }

    #expect(registry.canDetachProject(moved.commonDirectory, selectable: selectable))
    let didDetach = registry.detachProject(
      moved.commonDirectory, to: second, selectable: selectable)

    #expect(didDetach)
    #expect(registry.windows.map(\.id) == [second, .initial])
    #expect(registry.selection == moved.commonDirectory)
    #expect(registry.window(.initial)?.selection == first.commonDirectory)
    #expect(registry.projects == projects)
    #expect(registry.projects(in: .initial) == [offline, first, last])
    #expect(registry.projects(in: second) == [moved])
    #expect(registry.window(of: moved.commonDirectory) == second)
    #expect(registry.window(of: offline.commonDirectory) == .initial)
  }

  @Test("切り出せない Project と使用済み ID を拒否し、registry 全体を保つ")
  func detachRejectionsPreserveRegistry() throws {
    let alpha = try project("alpha").commonDirectory
    let beta = try project("beta").commonDirectory
    let missing = try project("missing").commonDirectory
    let original = try registry([project("alpha"), project("beta")])
    var registry = original

    #expect(!registry.canDetachProject(missing) { _ in true })
    let missingResult = registry.detachProject(missing, to: second) { _ in true }
    #expect(!missingResult)
    #expect(registry == original)

    #expect(!registry.canDetachProject(alpha) { $0 == beta })
    let offlineResult = registry.detachProject(alpha, to: second) { $0 == beta }
    #expect(!offlineResult)
    #expect(registry == original)

    #expect(!registry.canDetachProject(alpha) { $0 == alpha })
    let soleReachableResult = registry.detachProject(alpha, to: second) { $0 == alpha }
    #expect(!soleReachableResult)
    #expect(registry == original)

    let duplicateIDResult = registry.detachProject(alpha, to: .initial) { _ in true }
    #expect(!duplicateIDResult)
    #expect(registry == original)
  }

  @Test("別のウィンドウにだけ選べる候補があっても切り出せない")
  func detachRequiresAnotherSelectableProjectInSource() throws {
    let alpha = try project("alpha")
    let beta = try project("beta")
    let original = restored(
      [alpha, beta], membership(.initial, [alpha], alpha), membership(second, [beta], beta))
    try #require(original.window(of: beta.commonDirectory) == second)
    var registry = original

    #expect(!registry.canDetachProject(alpha.commonDirectory) { _ in true })
    let didDetach = registry.detachProject(alpha.commonDirectory, to: third) { _ in true }
    #expect(!didDetach)
    #expect(registry == original)
  }

  @Test("結合で空になった移動元を消し、移動先を先頭にして移した Project を選ぶ")
  func mergeRemovesEmptySource() throws {
    let alpha = try project("alpha")
    let beta = try project("beta")
    var registry = restored(
      [alpha, beta], membership(.initial, [alpha], alpha), membership(second, [beta], beta))

    let didMerge = registry.mergeProject(alpha.commonDirectory, into: second) { _ in true }

    #expect(didMerge)
    #expect(registry.windows.map(\.id) == [second])
    #expect(registry.selection == alpha.commonDirectory)
    #expect(registry.projects(in: second) == [alpha, beta])
    #expect(registry.window(of: alpha.commonDirectory) == second)
    #expect(registry.window(.initial) == nil)
  }

  @Test("結合を拒否する4条件で registry 全体を保つ")
  func mergeRejectionsPreserveRegistry() throws {
    let alpha = try project("alpha")
    let beta = try project("beta")
    let missing = try project("missing").commonDirectory
    let original = restored(
      [alpha, beta], membership(.initial, [alpha], alpha), membership(second, [beta], beta))
    try #require(original.window(of: beta.commonDirectory) == second)
    var registry = original

    let missingResult = registry.mergeProject(missing, into: second) { _ in true }
    #expect(!missingResult)
    #expect(registry == original)

    let offlineResult = registry.mergeProject(alpha.commonDirectory, into: second) {
      $0 == beta.commonDirectory
    }
    #expect(!offlineResult)
    #expect(registry == original)

    let unknownResult = registry.mergeProject(alpha.commonDirectory, into: unknown) { _ in true }
    #expect(!unknownResult)
    #expect(registry == original)

    let sameWindowResult = registry.mergeProject(beta.commonDirectory, into: second) { _ in true }
    #expect(!sameWindowResult)
    #expect(registry == original)
  }

  @Test("結合で選択中の Project を移すと移動元では選べる先頭を選ぶ")
  func mergeReselectsFirstReachableProjectInSource() throws {
    let offline = try project("offline")
    let moved = try project("moved")
    let first = try project("first")
    let later = try project("later")
    let destination = try project("destination")
    var registry = restored(
      [offline, moved, first, later, destination],
      membership(.initial, [offline, moved, first, later], moved),
      membership(second, [destination], destination)
    )

    let didMerge = registry.mergeProject(moved.commonDirectory, into: second) {
      $0 != offline.commonDirectory
    }

    #expect(didMerge)
    #expect(registry.window(.initial)?.selection == first.commonDirectory)
    #expect(registry.projects(in: .initial) == [offline, first, later])
    #expect(registry.projects(in: second) == [moved, destination])
  }

  @Test("到達できない Project だけが残る結合元は所属を保ち、表示から外れる")
  func mergeKeepsUnreachableSource() throws {
    let moved = try project("moved")
    let offline = try project("offline")
    let destination = try project("destination")
    var registry = restored(
      [moved, offline, destination],
      membership(.initial, [moved, offline], moved),
      membership(second, [destination], destination)
    )
    let selectable: (WorktreeIdentity) -> Bool = { $0 == moved.commonDirectory }

    let didMerge = registry.mergeProject(
      moved.commonDirectory, into: second, selectable: selectable)

    #expect(didMerge)
    #expect(registry.windows.map(\.id) == [second, .initial])
    #expect(registry.selection == moved.commonDirectory)
    #expect(registry.window(.initial)?.selection == nil)
    #expect(registry.projects(in: .initial) == [offline])
    #expect(registry.window(of: offline.commonDirectory) == .initial)
    #expect(registry.visibleWindows(selectable: selectable).map(\.id) == [second])
    #expect(registry.visibleWindows { _ in false }.map(\.id) == [second])
  }

  @Test("選択中でない Project を移しても移動元の選択はそのまま", arguments: [true, false])
  func movingUnselectedProjectKeepsSourceSelection(detach: Bool) throws {
    let first = try project("first")
    let moved = try project("moved")
    let selected = try project("selected")
    let destination = try project("destination")
    var registry =
      detach
      ? self.registry([first, moved, selected])
      : restored(
        [first, moved, selected, destination],
        membership(.initial, [first, moved, selected], selected),
        membership(second, [destination], destination)
      )

    let didMove =
      detach
      ? registry.detachProject(moved.commonDirectory, to: second) { _ in true }
      : registry.mergeProject(moved.commonDirectory, into: second) { _ in true }

    #expect(didMove)
    #expect(registry.window(.initial)?.selection == selected.commonDirectory)
    #expect(registry.window(second)?.selection == moved.commonDirectory)
  }

  @Test("3枚を使用した順に閉じると、その次に使ったウィンドウへ選択を保って戻る")
  func sequentialClosesFollowUsageOrder() throws {
    let alpha = try project("alpha")
    let beta = try project("beta")
    let gamma = try project("gamma")
    var registry = restored(
      [alpha, beta, gamma],
      membership(.initial, [alpha], alpha),
      membership(second, [beta], beta),
      membership(third, [gamma], gamma)
    )
    let usedThird = registry.useWindow(third)
    let usedSecond = registry.useWindow(second)
    #expect(usedThird)
    #expect(usedSecond)
    #expect(registry.windows.map(\.id) == [second, third, .initial])
    #expect(registry.selection == beta.commonDirectory)

    let closedSecond = registry.closeWindow(second) { _ in true }
    #expect(closedSecond)
    #expect(registry.windows.map(\.id) == [third, .initial])
    #expect(registry.projects(in: third) == [beta, gamma])
    #expect(registry.selection == gamma.commonDirectory)

    let closedThird = registry.closeWindow(third) { _ in true }
    #expect(closedThird)
    #expect(registry.windows.map(\.id) == [.initial])
    #expect(registry.projects(in: .initial) == [alpha, beta, gamma])
    #expect(registry.selection == alpha.commonDirectory)
  }

  @Test("背後のウィンドウを閉じると、表示できる最も最近のウィンドウに全 Project を移す")
  func closingBackgroundWindowSkipsUnreachableDestination() throws {
    let hidden = try project("hidden")
    let reachable = try project("reachable")
    let moved = try project("moved")
    let offline = try project("offline")
    var registry = restored(
      [hidden, reachable, moved, offline],
      membership(.initial, [hidden], hidden),
      membership(second, [reachable], reachable),
      membership(third, [moved, offline], moved)
    )
    let selectable: (WorktreeIdentity) -> Bool = {
      $0 == reachable.commonDirectory || $0 == moved.commonDirectory
    }

    #expect(registry.visibleWindows(selectable: selectable).map(\.id) == [second, third])
    let didClose = registry.closeWindow(third, selectable: selectable)

    #expect(didClose)
    #expect(registry.windows.map(\.id) == [second, .initial])
    #expect(registry.selection == reachable.commonDirectory)
    #expect(registry.projects(in: second) == [reachable, moved, offline])
    #expect(registry.projects(in: .initial) == [hidden])
    #expect(registry.window(of: offline.commonDirectory) == second)
  }

  @Test("移動先に選べる Project が無ければ閉じず、registry 全体を保つ")
  func closeWithoutSelectableDestinationPreservesRegistry() throws {
    let alpha = try project("alpha")
    let offline = try project("offline")
    let original = restored(
      [alpha, offline],
      membership(.initial, [alpha], alpha),
      membership(second, [offline], offline)
    )
    try #require(original.window(of: offline.commonDirectory) == second)
    var registry = original

    let didClose = registry.closeWindow(.initial) { $0 == alpha.commonDirectory }

    #expect(!didClose)
    #expect(registry == original)
  }

  @Test("未知のウィンドウと最後の1枚は閉じず、未知と先頭のウィンドウは使った順を変えない")
  func closeAndUseRejectionsPreserveRegistry() throws {
    let original = try registry([project("alpha")])
    var registry = original

    let closedUnknown = registry.closeWindow(unknown) { _ in true }
    #expect(!closedUnknown)
    #expect(registry == original)

    let closedLast = registry.closeWindow(.initial) { _ in true }
    #expect(!closedLast)
    #expect(registry == original)

    let usedUnknown = registry.useWindow(unknown)
    #expect(!usedUnknown)
    #expect(registry == original)

    let usedFront = registry.useWindow(.initial)
    #expect(!usedFront)
    #expect(registry == original)
  }

  @Test("Project の選択はその所属先だけを更新し、使った順も更新する")
  func selectUpdatesOwningWindowAndUsageOrder() throws {
    let alpha = try project("alpha")
    let beta = try project("beta")
    let gamma = try project("gamma")
    var registry = restored(
      [alpha, beta, gamma],
      membership(.initial, [alpha], alpha),
      membership(second, [beta, gamma], gamma)
    )

    let didSelect = registry.select(beta.commonDirectory)

    #expect(didSelect)
    #expect(registry.windows.map(\.id) == [second, .initial])
    #expect(registry.selection == beta.commonDirectory)
    #expect(registry.window(.initial)?.selection == alpha.commonDirectory)
    let selectedAgain = registry.select(beta.commonDirectory)
    #expect(selectedAgain)
  }

  @Test("登録先は実在する指定先、nil と未知 ID なら最後に使ったウィンドウ")
  func registerUsesExplicitOrMostRecentWindow() throws {
    let alpha = try project("alpha")
    let beta = try project("beta")
    let explicit = try project("explicit")
    let implicit = try project("implicit")
    let fallback = try project("fallback")
    var registry = restored(
      [alpha, beta], membership(.initial, [alpha], alpha), membership(second, [beta], beta))

    let explicitResult = registry.register(explicit, in: second)
    #expect(explicitResult == .added)
    #expect(registry.windows.map(\.id) == [second, .initial])
    #expect(registry.selection == explicit.commonDirectory)
    #expect(registry.projects(in: second) == [beta, explicit])

    let implicitResult = registry.register(implicit, in: nil)
    #expect(implicitResult == .added)
    #expect(registry.selection == implicit.commonDirectory)

    let fallbackResult = registry.register(fallback, in: unknown)
    #expect(fallbackResult == .added)
    #expect(registry.selection == fallback.commonDirectory)
    #expect(registry.windows.map(\.id) == [second, .initial])
    #expect(registry.projects(in: second) == [beta, explicit, implicit, fallback])
    #expect(registry.projects(in: .initial) == [alpha])
    #expect(registry.projects == [alpha, beta, explicit, implicit, fallback])
  }

  @Test("登録済みなら指定したウィンドウに移さず、所属先で選ぶ")
  func duplicateRegistrationSelectsInExistingWindow() throws {
    let alpha = try project("alpha")
    let beta = try project("beta")
    let gamma = try project("gamma")
    var registry = restored(
      [alpha, beta, gamma],
      membership(.initial, [alpha], alpha),
      membership(second, [beta, gamma], gamma)
    )
    let duplicate = RegisteredProject(commonDirectory: beta.commonDirectory, directory: "/other")

    let result = registry.register(duplicate, in: .initial)

    #expect(result == .alreadyRegistered)
    #expect(registry.windows.map(\.id) == [second, .initial])
    #expect(registry.window(of: beta.commonDirectory) == second)
    #expect(registry.selection == beta.commonDirectory)
    #expect(registry.projects == [alpha, beta, gamma])
  }

  @Test("登録解除は同じウィンドウの先頭を選び、空のウィンドウを最後の1枚まで除く")
  func unregisterRepairsLocalSelectionAndPreservesLastID() throws {
    let alpha = try project("alpha")
    let beta = try project("beta")
    let gamma = try project("gamma")
    var registry = restored(
      [beta, alpha, gamma],
      membership(second, [beta], beta),
      membership(.initial, [alpha, gamma], gamma)
    )

    registry.unregister(gamma.commonDirectory)
    #expect(registry.selection == beta.commonDirectory)
    #expect(registry.window(.initial)?.selection == alpha.commonDirectory)
    #expect(registry.window(of: gamma.commonDirectory) == nil)

    registry.unregister(alpha.commonDirectory)
    #expect(registry.windows.map(\.id) == [second])
    #expect(registry.selection == beta.commonDirectory)

    registry.unregister(beta.commonDirectory)
    #expect(registry.windows.map(\.id) == [second])
    #expect(registry.selection == nil)
    #expect(registry.projects.isEmpty)
  }
}

extension ProjectWindowTests {
  @Test("選び直しは各ウィンドウの選択を直し、見える最も最近のウィンドウを先頭にする")
  func reselectRepairsEveryWindowAndPromotesFirstVisibleWindow() throws {
    let hidden = try project("hidden")
    let offline = try project("offline")
    let first = try project("first")
    let later = try project("later")
    let selected = try project("selected")
    var registry = restored(
      [hidden, offline, first, later, selected],
      membership(.initial, [hidden], hidden),
      membership(second, [offline, first, later], offline),
      membership(third, [selected], selected)
    )

    registry.reselect { $0 != hidden.commonDirectory && $0 != offline.commonDirectory }

    #expect(registry.windows.map(\.id) == [second, .initial, third])
    #expect(registry.selection == first.commonDirectory)
    #expect(registry.window(.initial)?.selection == nil)
    #expect(registry.window(third)?.selection == selected.commonDirectory)
    #expect(registry.projects(in: .initial) == [hidden])
    #expect(registry.projects(in: second) == [offline, first, later])
  }

  @Test("選べる Project がどこにもなければ、全選択を消して使用順と所属を保つ")
  func reselectWithNoSelectableProjectsPreservesWindowOrder() throws {
    let alpha = try project("alpha")
    let beta = try project("beta")
    var registry = restored(
      [alpha, beta], membership(second, [beta], beta), membership(.initial, [alpha], alpha))

    registry.reselect { _ in false }

    #expect(registry.windows.map(\.id) == [second, .initial])
    #expect(registry.windows.allSatisfy { $0.selection == nil })
    #expect(registry.projects(in: second) == [beta])
    #expect(registry.projects(in: .initial) == [alpha])
  }

  @Test("隣の選択はウィンドウ内で循環し、全体の並べ替えを反映する", arguments: [true, false])
  func adjacentSelectionUsesOnlyActiveWindowAndGlobalOrder(forward: Bool) throws {
    let alpha = try project("alpha")
    let outside = try project("outside")
    let beta = try project("beta")
    let gamma = try project("gamma")
    var registry = restored(
      [alpha, outside, beta, gamma],
      membership(.initial, [alpha, beta, gamma], beta),
      membership(second, [outside], outside)
    )
    let didReorder = registry.moveProject(beta.commonDirectory, to: forward ? 3 : 0)
    #expect(didReorder)
    let expectedProjects = forward ? [alpha, gamma, beta] : [beta, alpha, gamma]
    #expect(registry.projects(in: .initial) == expectedProjects)
    let original = registry

    let adjacent = registry.adjacentSelection(forward: forward) { $0 != alpha.commonDirectory }
    #expect(adjacent == gamma.commonDirectory)
    #expect(registry.adjacentSelection(forward: forward) { $0 == outside.commonDirectory } == nil)
    #expect(registry == original)
  }
}
