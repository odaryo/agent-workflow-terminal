import Foundation
import TerminalCore
import Testing

@Suite("Claude Code 2.1.348 の質問と許可 (Issue #1042)")
struct ClaudeCodeAdapterPromptTests {
  private let navigationLine = "  ↑/↓ to navigate · enter to select · esc to cancel\n"
  private let overflowQuestionFixture = "claude-2.1.348-askquestion-overflow-80x24"
  private let overflowQuestionLine = "  │ design document?\n"
  private let overflowMarkerLine = " ↑ 7 more lines\n"

  @Test(
    "質問と許可は初回観測・画面変化直後も検出する",
    arguments: [nil, 0.5] as [TimeInterval?]
  )
  func promptsAreDetectedBeforeScreenSettles(elapsed: TimeInterval?) throws {
    let fixtures = try AgentStateFixture.load(prefix: "claude-2.1.348-")
    for fixture in fixtures
    where fixture.expectedState == "question" || fixture.expectedState == "permission" {
      let state = classify(fixture, elapsed: elapsed)
      #expect(state == fixture.expectedState, Comment(rawValue: fixture.fileName))
    }
  }

  @Test(
    "応答本文の引用は初回観測・画面変化直後も判断待ちにしない",
    arguments: [
      "claude-2.1.348-quoted-prompts-in-reply",
      "claude-2.1.348-quoted-prompts-streaming",
      "claude-2.1.348-model-picker-below-quoted-question",
      "claude-2.1.348-hooks-dialog-below-quoted-question",
      "claude-2.1.348-add-dir-dialog-below-quoted-trust",
      "claude-2.1.348-quoted-overflow-in-reply",
      "claude-2.1.348-quoted-overflow-streaming-40x12",
      "claude-2.1.348-add-dir-dialog-80x24",
    ], [nil, 0.5] as [TimeInterval?]
  )
  func quotedPromptsDoNotRequireAttention(fileName: String, elapsed: TimeInterval?) throws {
    let fixture = try loadFixture(named: fileName)
    let state = classify(fixture, elapsed: elapsed)
    #expect(state != "question")
    #expect(state != "permission")
  }

  @Test(
    "§12.8 trust prompt は Yes にカーソルがある場合も初回観測・画面変化直後に Permission",
    arguments: [nil, 0.0] as [TimeInterval?]
  )
  func trustPromptWithYesSelectedIsPermission(elapsed: TimeInterval?) throws {
    let fixture = try loadFixture(named: "claude-2.1.348-trust-prompt")
    let clearedScreen = fixture.screen.replacingOccurrences(
      of: " ❯ No, exit\n", with: "   No, exit\n")
    try #require(clearedScreen != fixture.screen)
    let selectedScreen = clearedScreen.replacingOccurrences(
      of: "   Yes, I trust this folder\n", with: " ❯ Yes, I trust this folder\n")
    try #require(selectedScreen != clearedScreen)
    #expect(classify(fixture, elapsed: elapsed, screen: selectedScreen) == "permission")
  }

  @Test("質問の引用に完了行と入力欄が続く場合は判断待ちにしない (Issue #645)")
  func questionAboveCompletionAndInputDoesNotRequireAttention() throws {
    let fixture = try loadFixture(named: "claude-2.1.348-askquestion")
    let separator = String(repeating: "─", count: 160)
    let completion = ["✻ Churned for 0s · done 4:51 PM", "", separator, "❯\u{00A0}", separator, ""]
      .joined(separator: "\n")
    let screen = fixture.screen.replacingOccurrences(
      of: navigationLine, with: navigationLine + completion)
    try #require(screen != fixture.screen)
    let state = classify(fixture, elapsed: 2.0, screen: screen)
    #expect(state != "question")
    #expect(state != "permission")
  }

  @Test("操作案内の無い質問の見出しは Question にしない")
  func questionWithoutNavigationIsNotQuestion() throws {
    let fixture = try loadFixture(named: "claude-2.1.348-askquestion")
    let screen = fixture.screen.replacingOccurrences(of: navigationLine, with: "")
    try #require(screen != fixture.screen)
    #expect(classify(fixture, elapsed: 2.0, screen: screen) != "question")
  }

  @Test("選択肢の行が無い質問の見出しは Question にしない")
  func questionWithoutChoicesIsNotQuestion() throws {
    let fixture = try loadFixture(named: "claude-2.1.348-askquestion")
    let choiceLines = ["  ❯ 1. Red\n", "    2. Blue\n", "    3. Type something else\n"]
    let screen = choiceLines.reduce(fixture.screen) { screen, line in
      screen.replacingOccurrences(of: line, with: "")
    }
    try #require(screen != fixture.screen)
    #expect(classify(fixture, elapsed: 2.0, screen: screen) != "question")
  }

  @Test("列 4 の質問の見出しは Question にしない")
  func questionWithIndentedHeadingIsNotQuestion() throws {
    let fixture = try loadFixture(named: "claude-2.1.348-askquestion")
    let screen = fixture.screen.replacingOccurrences(
      of: "  Ask · Color\n", with: "    Ask · Color\n")
    try #require(screen != fixture.screen)
    #expect(classify(fixture, elapsed: 2.0, screen: screen) != "question")
  }

  @Test("質問を引用した本文の下に Bash の許可画面がある場合は Permission")
  func permissionBelowQuotedQuestionIsPermission() throws {
    let fixture = try loadFixture(named: "claude-2.1.348-permission-bash")
    let dialogStart = try #require(
      fixture.screen.range(of: #"(?m)^─+\n Bash command\n"#, options: .regularExpression))
    let quotedQuestion = """
        Ask · Color

        Which color do you prefer?
        ❯ 1. Red
          2. Blue
      """
    var screen = fixture.screen
    screen.insert(contentsOf: quotedQuestion + "\n", at: dialogStart.lowerBound)
    try #require(screen != fixture.screen)
    #expect(classify(fixture, elapsed: 2.0, screen: screen) == "permission")
  }

  @Test("質問の引用と plan 承認の間に完了行がある場合は Permission")
  func planApprovalBelowQuotedQuestionAndCompletionIsPermission() throws {
    let fixture = try loadFixture(named: "claude-2.1.348-plan-exit-below-quoted-question")
    let screen = fixture.screen.replacingOccurrences(
      of: #"(?m)^▔+$"#, with: "✻ Churned for 0s · done 5:20 PM", options: .regularExpression)
    try #require(screen != fixture.screen)
    #expect(classify(fixture, elapsed: 2.0, screen: screen) == "permission")
  }

  @Test(
    "見出しが画面外でも許可や plan 承認の文言を含む質問は Question (Issue #1045)",
    arguments: ["Do you want to use Redis for the cache?", "Would you like to proceed?"]
  )
  func overflowQuestionWithApprovalWordingIsQuestion(question: String) throws {
    let fixture = try loadFixture(named: overflowQuestionFixture)
    let screen = fixture.screen.replacingOccurrences(
      of: overflowQuestionLine, with: "  │ \(question)\n")
    try #require(screen != fixture.screen)
    #expect(classify(fixture, elapsed: 2.0, screen: screen) == "question")
  }

  @Test(
    "見出しが画面外の質問は正しい位置の省略行が必要 (Issue #1045)",
    arguments: ["", "   ↑ 7 more lines\n"]
  )
  func overflowQuestionRequiresAlignedOverflowMarker(replacement: String) throws {
    let fixture = try loadFixture(named: overflowQuestionFixture)
    let screen = fixture.screen.replacingOccurrences(of: overflowMarkerLine, with: replacement)
    try #require(screen != fixture.screen)
    #expect(classify(fixture, elapsed: 2.0, screen: screen) != "question")
  }

  @Test("見出しが画面外の質問で操作案内が列 4 にあれば判断待ちにしない (Issue #1045)")
  func overflowQuestionWithIndentedNavigationDoesNotRequireAttention() throws {
    let fixture = try loadFixture(named: overflowQuestionFixture)
    let screen = fixture.screen.replacingOccurrences(
      of: navigationLine, with: "  " + navigationLine)
    try #require(screen != fixture.screen)
    let state = classify(fixture, elapsed: 2.0, screen: screen)
    #expect(state != "question")
    #expect(state != "permission")
  }

  @Test("見出しが画面外の質問の省略行の直前に入力欄がある場合は判断待ちにしない (Issue #645)")
  func overflowQuestionAboveInputDoesNotRequireAttention() throws {
    let fixture = try loadFixture(named: overflowQuestionFixture)
    let marker = try #require(fixture.screen.range(of: overflowMarkerLine))
    let separator = String(repeating: "─", count: 80)
    let input = [separator, "❯\u{00A0}", separator, ""].joined(separator: "\n")
    var screen = fixture.screen
    screen.insert(contentsOf: input, at: marker.lowerBound)
    try #require(screen != fixture.screen)
    let state = classify(fixture, elapsed: 2.0, screen: screen)
    #expect(state != "question")
    #expect(state != "permission")
  }

  @Test("見出しが画面外の質問で操作案内の字下げが揃わなければ判断待ちにしない (Issue #1045)")
  func overflowQuestionWithMisalignedFooterDoesNotRequireAttention() throws {
    let fixture = try loadFixture(named: "claude-2.1.348-askquestion-overflow-typed-40x12")
    let screen = fixture.screen.replacingOccurrences(
      of: "\n  Vim · esc to cancel\n", with: "\n Vim · esc to cancel\n")
    try #require(screen != fixture.screen)
    let state = classify(fixture, elapsed: 2.0, screen: screen)
    #expect(state != "question")
    #expect(state != "permission")
  }

  @Test("見出しが画面外の質問で操作案内が esc to cancel で終わらなければ Question にしない (Issue #1045)")
  func overflowQuestionWithoutCancelSuffixIsNotQuestion() throws {
    let fixture = try loadFixture(named: overflowQuestionFixture)
    let screen = fixture.screen.replacingOccurrences(
      of: navigationLine, with: "  ↑/↓ to navigate · enter to select\n")
    try #require(screen != fixture.screen)
    #expect(classify(fixture, elapsed: 2.0, screen: screen) != "question")
  }

  @Test(
    "見出しが画面外の質問の上に区切りや完了行があれば Question にしない (Issue #645)",
    arguments: [
      String(repeating: "─", count: 80),
      String(repeating: "▔", count: 80),
      "✻ Churned for 0s · done 4:51 PM",
    ]
  )
  func overflowQuestionBelowSeparatorOrCompletionIsNotQuestion(line: String) throws {
    let fixture = try loadFixture(named: overflowQuestionFixture)
    let screen = fixture.screen.replacingOccurrences(
      of: overflowQuestionLine, with: line + "\n" + overflowQuestionLine)
    try #require(screen != fixture.screen)
    #expect(classify(fixture, elapsed: 2.0, screen: screen) != "question")
  }

  @Test("省略行の下に空でない行が4行以上あれば Question にしない (Issue #1045)")
  func overflowQuestionWithFourNonemptyLinesBelowMarkerIsNotQuestion() throws {
    let fixture = try loadFixture(named: overflowQuestionFixture)
    let screen = fixture.screen.replacingOccurrences(
      of: overflowMarkerLine, with: overflowMarkerLine + "  extra 1\n  extra 2\n  extra 3\n")
    try #require(screen != fixture.screen)
    #expect(classify(fixture, elapsed: 2.0, screen: screen) != "question")
  }

  @Test("見出しが画面外の Bash 許可の省略行の直前に入力欄がある場合は Permission にしない (Issue #645)")
  func overflowPermissionAboveInputIsNotPermission() throws {
    let fixture = try loadFixture(named: "claude-2.1.348-permission-overflow-bash-26x12")
    let marker = try #require(
      fixture.screen.range(of: #"(?m)^ ↑ \d+ more lines\n"#, options: .regularExpression))
    let separator = String(repeating: "─", count: 26)
    let input = [separator, "❯\u{00A0}", separator, ""].joined(separator: "\n")
    var screen = fixture.screen
    screen.insert(contentsOf: input, at: marker.lowerBound)
    try #require(screen != fixture.screen)
    #expect(classify(fixture, elapsed: 2.0, screen: screen) != "permission")
  }

  @Test(
    "§12.8 26 列の trust prompt は Yes にカーソルがある場合も初回観測・画面変化直後に Permission",
    arguments: [nil, 0.0] as [TimeInterval?]
  )
  func narrowTrustPromptWithYesSelectedIsPermission(elapsed: TimeInterval?) throws {
    let fixture = try loadFixture(named: "claude-2.1.348-trust-prompt-narrow-26")
    let clearedScreen = fixture.screen.replacingOccurrences(
      of: " ❯ No, exit\n", with: "   No, exit\n")
    try #require(clearedScreen != fixture.screen)
    let selectedScreen = clearedScreen.replacingOccurrences(
      of: "   Yes, I trust this\n", with: " ❯ Yes, I trust this\n")
    try #require(selectedScreen != clearedScreen)
    #expect(classify(fixture, elapsed: elapsed, screen: selectedScreen) == "permission")
  }

  @Test("26 列の trust の引用に完了行と入力欄が続く場合は Permission にしない (Issue #645)")
  func narrowTrustPromptAboveCompletionAndInputIsNotPermission() throws {
    let fixture = try loadFixture(named: "claude-2.1.348-trust-prompt-narrow-26")
    let folderLine = try #require(
      fixture.screen.range(of: #"(?m)^ Folder: .*\n"#, options: .regularExpression))
    let separator = String(repeating: "─", count: 26)
    let completion = ["✻ Churned for 0s · done 4:51 PM", "", separator, "❯\u{00A0}", separator, ""]
      .joined(separator: "\n")
    var screen = fixture.screen
    screen.insert(contentsOf: completion, at: folderLine.upperBound)
    try #require(screen != fixture.screen)
    #expect(classify(fixture, elapsed: 2.0, screen: screen) != "permission")
  }

  private func loadFixture(named fileName: String) throws -> AgentStateFixture {
    let fixtures = try AgentStateFixture.load(prefix: fileName)
    return try #require(fixtures.first { $0.fileName == fileName })
  }

  private func classify(
    _ fixture: AgentStateFixture, elapsed: TimeInterval?, screen: String? = nil
  ) -> String {
    let signals = AgentSignals(
      paneTitle: fixture.paneTitle, screenText: screen ?? fixture.screen,
      styledScreenText: screen == nil ? fixture.styledScreen : nil,
      secondsSinceScreenChange: elapsed, hasObservedScreenChange: true, observedAt: .distantPast
    )
    return fixtureState(
      of: ClaudeCodeAdapter().classify(signals: signals, liveness: fixture.liveness))
  }
}
