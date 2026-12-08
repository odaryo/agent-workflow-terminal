import TerminalCore
import Testing

@testable import AgentWorkflowTerminalApp

@Suite("§5.5 開いている Project ウィンドウの調整")
struct ProjectWindowsTests {
  private let first = ProjectWindowID.initial
  private let second = ProjectWindowID(rawValue: "second")
  private let third = ProjectWindowID(rawValue: "third")

  @Test("表示対象のウィンドウが開いていれば対象外だけを閉じる")
  func keepsOpenVisibleWindows() {
    let changes = projectWindowChanges(open: [first, second], visible: [second, third])
    #expect(changes.closing == [first])
    #expect(changes.replacement == nil)
  }

  @Test("全部閉じることになる場合は1枚を表示対象の先頭へ差し替える")
  func replacesLastOpenWindow() {
    let changes = projectWindowChanges(open: [second, first], visible: [third])
    #expect(changes.closing == [first])
    #expect(changes.replacement == .init(from: second, to: third))
  }

  @Test("Project ウィンドウが閉じていれば開かない")
  func staysClosed() {
    let changes = projectWindowChanges(open: [], visible: [first])
    #expect(changes.closing.isEmpty)
    #expect(changes.replacement == nil)
  }
}

@Suite("§5.5 Project の登録解除を確認するウィンドウ")
struct ProjectUnregisterWindowTests {
  private let lastUsed = ProjectWindowID.initial
  private let owner = ProjectWindowID(rawValue: "owner")

  @Test("所属先が表示対象なら、最後に使ったウィンドウより優先する")
  func prefersVisibleOwner() {
    #expect(
      unregisterConfirmationWindow(
        owner: owner, visible: [lastUsed, owner], lastUsed: lastUsed) == owner)
  }

  @Test("所属先が表示対象外なら、最後に使ったウィンドウを使う")
  func fallsBackWhenOwnerIsHidden() {
    #expect(
      unregisterConfirmationWindow(
        owner: owner, visible: [lastUsed], lastUsed: lastUsed) == lastUsed)
  }

  @Test("所属先が消えた場合も、その時点で最後に使ったウィンドウを使う")
  func fallsBackWhenOwnerIsMissing() {
    #expect(
      unregisterConfirmationWindow(
        owner: nil, visible: [lastUsed], lastUsed: lastUsed) == lastUsed)
  }
}

@Suite("§5.5 Project ウィンドウの名前")
struct ProjectWindowTitleTests {
  @Test("設定の順で表示名をつなぎ、伏せた名前を使う")
  func usesPresentedNamesInProjectOrder() throws {
    let secretID = try #require(WorktreeIdentity(rawValue: "/secret/.git"))
    let publicID = try #require(WorktreeIdentity(rawValue: "/public/.git"))
    let masked = RegisteredProject(
      commonDirectory: secretID, directory: "/secret", masksName: true)
    let publicProject = RegisteredProject(
      commonDirectory: publicID, directory: "/public")
    let unreachableID = try #require(WorktreeIdentity(rawValue: "/unreachable/.git"))
    let unreachable = RegisteredProject(
      commonDirectory: unreachableID, directory: "/unreachable")
    let title = projectWindowTitle([masked, unreachable, publicProject]) { $0 != unreachableID }

    #expect(title == "\(masked.presentedName)、public")
    #expect(!title.contains("secret"))
  }

  @Test("到達できる Project がなければアプリ名を使う")
  func usesApplicationNameForEmptyWindow() {
    #expect(projectWindowTitle([]) { _ in false } == "Agent Workflow Terminal")
  }
}
