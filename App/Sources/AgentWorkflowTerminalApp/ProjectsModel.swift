import Adapters
import Carbon
import Foundation
import SwiftUI
import TerminalCore

/// 登録済み Project 1件の、この起動での状態。
enum ProjectSlot {
  /// worktree の検出を回しているモデル。選択されていなくても作る — Overview (#189) と通知 (#190) が
  /// 非選択 Project の worktree 一覧を引くため。端末を作るのは選択中の Project の view だけ。
  case available(AppModel)
  /// 到達できない。一覧には理由付きで並べ、選択させない (Issue #372)。
  case unavailable(String)
}

/// 登録済み Project の集合と、メイン window に表示する1件の選択 (Issue #372)。
///
/// Project ごとの状態は `AppModel` が持ち、tmux runner と pane 状態 feed は `dependencies` を通して
/// 全 `AppModel` で共有する。
@MainActor
final class ProjectsModel: ObservableObject {
  @Published private(set) var registry = ProjectRegistry()
  @Published private(set) var slots: [WorktreeIdentity: ProjectSlot] = [:]
  /// 一覧を読み終えるまでは「登録が0件」と断定しない。読む前に空の状態を出すと、登録済みの
  /// ユーザーに一瞬「Project を追加」が見える (Issue #237 の M-1 と同じ種類の誤表示)。
  @Published private(set) var didLoad = false
  /// 端末を覆わずに伝える失敗 (保存できない、`--project` を解決できない、追加に失敗した等)。
  @Published var warning: String?

  /// Overview の行と通知の deep link が共用する移動。
  let navigator = AppNavigator()
  let projectViewLeases = ProjectViewLeaseStore()
  let shortcuts = ShortcutSettingsStore()
  /// `nil` は通知を出さない起動 (bundle の外)。
  let notifier: PaneNotifier?

  let dependencies: AppDependencies
  let resolver = GitProjectResolver(processRunner: FoundationProcessRunner())
  private let store: ProjectRegistryStore?
  /// 保存された一覧を読めなかった起動では `false`。読めなかったファイルを上書きすると、
  /// ユーザーが手で復旧できる可能性まで消える (`AppModel.canSave` と同じ理由)。
  private var canSave = false
  private var pendingSave: Task<Void, Never>?
  /// 確認ダイアログの内容。非 `nil` の間だけダイアログを出す。
  @Published private(set) var pendingUnregister: ProjectUnregisterReview?
  private let startup = DetachedOnceTask()
  private var globalHotKey: GlobalHotKey?
  var hostControlServer: HostControlSocketServer?
  var hostControlActivity: (any NSObjectProtocol)?
  var pendingHostControl: Task<HostControlResponse, Never>?
  let hostControlEnvironment = HostControlEnvironmentTask()

  init(dependencies: AppDependencies) {
    self.dependencies = dependencies
    store = dependencies.applicationSupportDirectory.map {
      ProjectRegistryStore(
        fileURL: ProjectRegistryStore.defaultFileURL(applicationSupportDirectory: $0))
    }
    notifier = PaneNotifier.make(navigator: navigator)
    navigator.projectWindows.projects = self
    notifier?.attach(self)
  }

  /// すぐ返る。`AppModel.run()` と同じく view の `.task` の寿命に乗せない (Issue #238)。
  func start() {
    startup.start { await self.load() }
  }

  func startGlobalHotKey() {
    guard globalHotKey == nil else { return }
    let hotKey = GlobalHotKey { [weak self] in
      guard let self else { return }
      navigator.toggleFromGlobalHotKey(selected: selectedModel)
    }
    globalHotKey = hotKey
    shortcuts.registerGlobalHotKey = { [weak self] combination in
      guard let self else { return nil }
      return registerGlobalHotKey(combination)
    }
    let combination = shortcuts.bindings.combination(for: .bringAppToFront)
    if let error = registerGlobalHotKey(combination) {
      shortcuts.showError(error, for: .bringAppToFront)
      navigator.overviewNotice =
        "\(ShortcutConversion.display(combination)): \(error)。他のアプリが同じキーを使っている可能性があります。"
    }
  }

  private func registerGlobalHotKey(_ combination: KeyCombination) -> String? {
    guard let mapped = ShortcutConversion.carbon(combination) else {
      return "このキーはシステム全体のショートカットに使えません"
    }
    guard let globalHotKey else { return nil }
    let status = globalHotKey.register(keyCode: mapped.keyCode, modifiers: mapped.modifiers)
    guard status != noErr else { return nil }
    let previous = shortcuts.bindings.combination(for: .bringAppToFront)
    if previous != combination, let old = ShortcutConversion.carbon(previous) {
      let restored = globalHotKey.register(keyCode: old.keyCode, modifiers: old.modifiers)
      if restored != noErr {
        navigator.overviewNotice =
          "\(ShortcutConversion.display(previous)) を再登録できませんでした (status \(restored))"
      }
    }
    return "登録できませんでした (status \(status))"
  }

  private func load() async {
    async let tmuxVersionWarning = Self.tmuxVersionWarning(runner: dependencies.tmuxRunner)
    async let gitVersionWarning = Self.gitVersionWarning()
    var restored = ProjectRegistry()
    if let store {
      do {
        if let saved = try await store.load() {
          restored = ProjectRegistry(restoring: saved)
        }
        canSave = true
      } catch {
        warning = "登録済みの Project の一覧を読めませんでした。この起動では保存しません: \(error)"
      }
    } else if dependencies.applicationSupportWarning == nil {
      warning = "Application Support を利用できないため、この起動では Project の一覧を保存しません。"
    }

    for project in restored.projects {
      slots[project.commonDirectory] = await makeSlot(for: project)
    }
    registry = restored

    switch dependencies.launchProject {
    case .none: break
    case .invalid(let reason): warning = reason
    case .directory(let directory): await register(directory: directory)
    }

    let startupWarnings = await [
      tmuxVersionWarning, gitVersionWarning, dependencies.tmuxError,
      dependencies.applicationSupportWarning, warning,
    ].compactMap { $0 }
    warning = startupWarnings.isEmpty ? nil : startupWarnings.joined(separator: "\n")
    registry.reselect(selectable: isSelectable)
    didLoad = true
    save()
    await startHostControl()
  }

  nonisolated private static func tmuxVersionWarning(runner: TmuxRunner?) async -> String? {
    guard let runner else { return nil }
    do {
      return ToolVersionWarnings.tmux(.success(try await runner.version(timeout: .seconds(5))))
    } catch {
      return ToolVersionWarnings.tmux(.failure(error))
    }
  }

  nonisolated private static func gitVersionWarning() async -> String? {
    do {
      let support = try await GitVersion.detect(
        processRunner: FoundationProcessRunner(), timeout: .seconds(5))
      return ToolVersionWarnings.git(.success(support))
    } catch {
      return ToolVersionWarnings.git(.failure(error))
    }
  }

  func register(directory: URL, in windowID: ProjectWindowID? = nil) async {
    let project: RegisteredProject
    do {
      project = try await resolver.resolve(directory: directory)
    } catch {
      warning = "Project を追加できません: \(Self.describe(error))"
      return
    }

    switch registry.register(project, in: windowID) {
    case .added:
      slots[project.commonDirectory] = makeAvailableSlot(for: project)
    case .alreadyRegistered:
      // 起動時に到達できなかった Project を同じ repository として選び直したなら、確かめ直す。
      // 一覧の `directory` は既存のものを保つので、到達可能性もそちらで判定する。
      if case .unavailable = slots[project.commonDirectory],
        let existing = registry.project(project.commonDirectory)
      {
        let slot = await makeSlot(for: existing)
        // await の間に同じ Project の追加が先に終わっていたり、登録解除されていたりする。
        // まだ到達不能のときだけ差し替え、そうでなければ作ったモデルを止めて捨てる —
        // 残すと同じ Project の AppModel が2つ rescan を回す。
        if case .unavailable = slots[project.commonDirectory] {
          slots[project.commonDirectory] = slot
        } else if case .available(let model) = slot {
          model.stop()
        }
      }
    }
    registry.reselect(selectable: isSelectable)
    save()
    presentRegisteredProject(project.commonDirectory)
  }

  func agentCommand(for project: WorktreeIdentity) -> String? {
    guard
      case .success(let command) = ProjectAgentCommand.normalized(
        registry.project(project)?.agentCommand ?? "")
    else { return nil }
    return command
  }

  func setAgentCommand(
    _ input: String, of commonDirectory: WorktreeIdentity
  ) -> ProjectAgentCommandSaveError? {
    if let error = setProjectAgentCommand(
      input, of: commonDirectory, canSave: canSave, registry: &registry)
    {
      return error
    }
    save()
    return nil
  }

  func setMasksName(_ masksName: Bool, of commonDirectory: WorktreeIdentity) {
    guard canSave else {
      warning = "Project の一覧を読み込めていないので保存できません"
      return
    }
    guard registry.setMasksName(masksName, of: commonDirectory) else { return }
    save()
  }

  func moveProject(_ commonDirectory: WorktreeIdentity, to destination: Int) {
    guard canSave else {
      warning = "Project の一覧を読み込めていないので保存できません"
      return
    }
    guard registry.moveProject(commonDirectory, to: destination) else { return }
    save()
  }

  /// 一覧から外すだけで、repository・tmux session・アプリ内データには触れない (設計書 §16.1)。
  /// その Project の端末は view ごと破棄され、tmux client が detach する。
  func unregister(_ commonDirectory: WorktreeIdentity) {
    if pendingUnregister?.id == commonDirectory { dismissUnregister() }
    if case .available(let model) = slots[commonDirectory] {
      model.stop()
    }
    slots[commonDirectory] = nil
    var updated = registry
    updated.unregister(commonDirectory)
    updated.reselect(selectable: isSelectable)
    updateWindowRegistry(updated)
    navigator.projectWindows.reconcile()
  }

  /// 確認に出す session と保存データを済ませてからダイアログを出す。結果が揃う前に出すと、
  /// 本文に載せる session 一覧が確認後に変わる。
  func requestUnregister(_ commonDirectory: WorktreeIdentity, bringToFront: Bool = false) async {
    guard let project = registry.project(commonDirectory) else { return }
    let review = await makeUnregisterReview(for: project)
    guard registry.project(commonDirectory) != nil else { return }
    pendingUnregister = review
    if bringToFront {
      navigator.presentProjectWindow(unregisterWindow(for: commonDirectory))
    }
  }

  func dismissUnregister() {
    pendingUnregister = nil
  }

  /// 順序には理由がある。`AppModel` の保存を待たないと、遅れて着いた保存が消したはずの
  /// `projects/<hash>/` を作り直す。session を kill する前に一覧から外すのは、表示中の端末が
  /// 終了表示になったり再 attach を試みたりしないため。
  func unregisterAndDelete(_ review: ProjectUnregisterReview) async {
    let commonDirectory = review.project.commonDirectory
    if case .available(let model) = slots[commonDirectory] {
      // stop() 後は保存が積まれない (`canSave`) ので、待つのは既に積まれた分だけで足りる。
      model.stop()
      await model.pendingSave?.value
    }
    let presentedName =
      registry.project(commonDirectory)?.presentedName ?? review.project.displayName
    unregister(commonDirectory)

    var problems = await kill(review.sessions)
    if review.inventoryLoadFailure != nil {
      problems.append("保存データを読めなかったため、アプリ内データは残しています。")
    } else if let store = review.store {
      problems.append(contentsOf: await remove(store))
    }

    if !problems.isEmpty {
      warning =
        "「\(presentedName)」の登録は解除しましたが、削除しきれていません。"
        + problems.joined(separator: " ")
    }
  }

  /// socket 欠落は、取り残された server が居ないと確認できたときだけ成功とする。居る場合と
  /// 確認できない場合は、session を終了できていないので問題として返す (Issue #500)。
  private func kill(_ sessions: [TmuxSessionName]) async -> [String] {
    guard let runner = dependencies.tmuxRunner else { return [] }
    let operations = TmuxSessionOperations(runner: runner)
    var problems: [String] = []
    for session in sessions {
      do {
        try await operations.kill(session: session)
      } catch {
        switch error {
        case .sessionNotFound, .serverNotRunning: break
        case .serverSocketMissing(let socketPath):
          let result = await TmuxOrphanedServerProbe().probe(socketPath: socketPath)
          if result != .absent {
            problems.append(
              "tmux session「\(session.rawValue)」を終了できませんでした: "
                + result.orphanedServerExplanation(socketPath: socketPath))
          }
        default: problems.append("tmux session「\(session.rawValue)」を終了できませんでした: \(error)")
        }
      }
    }
    return problems
  }

  private func remove(_ store: WorktreeInventoryStore) async -> [String] {
    do {
      guard let kept = try await store.remove().keptDirectory else { return [] }
      let entries = kept.entries.joined(separator: ", ")
      return ["保存データのディレクトリに他のファイルが残っています: \(kept.path) (\(entries))"]
    } catch {
      return ["保存データを削除できませんでした: \(error)"]
    }
  }

  func dismissWarning() {
    warning = nil
  }

  func showWarning(_ text: String) {
    warning = text
  }

  private func makeUnregisterReview(
    for project: RegisteredProject
  ) async
    -> ProjectUnregisterReview
  {
    var existing: [String] = []
    var listingFailure: String?
    if let runner = dependencies.tmuxRunner {
      do {
        existing = try await TmuxSessionOperations(runner: runner).list()
      } catch .serverSocketMissing(let socketPath) {
        let result = await TmuxOrphanedServerProbe().probe(socketPath: socketPath)
        if result != .absent {
          listingFailure = result.orphanedServerExplanation(socketPath: socketPath)
        }
      } catch {
        listingFailure = "\(error)"
      }
    } else {
      listingFailure = "tmux を使えない起動です"
    }

    let store = dependencies.applicationSupportDirectory.map {
      WorktreeInventoryStore(
        fileURL: WorktreeInventoryStore.defaultFileURL(
          applicationSupportDirectory: $0, projectRootIdentity: project.commonDirectory))
    }
    var saved: PersistedWorktreeInventory?
    var loadFailure: String?
    if let store {
      do {
        saved = try await store.load()
      } catch {
        loadFailure = "\(error)"
      }
    }

    var observed: [WorktreeIdentity] = []
    if case .available(let model) = slots[project.commonDirectory] {
      observed =
        (model.inventory.projectRoot.map { [$0.identity] } ?? [])
        + model.inventory.taskWorktrees.map(\.identity)
    }

    let sessions =
      listingFailure == nil
      ? ProjectSessionCleanup.sessions(
        projectCommonDirectory: project.commonDirectory, saved: saved, observed: observed,
        existingSessionNames: existing)
      : []
    return ProjectUnregisterReview(
      project: project, sessions: sessions, sessionListingFailure: listingFailure,
      inventoryLoadFailure: loadFailure, store: store)
  }

  func isSelectable(_ commonDirectory: WorktreeIdentity) -> Bool {
    if case .available = slots[commonDirectory] { return true }
    return false
  }

  private func makeSlot(for project: RegisteredProject) async -> ProjectSlot {
    switch await resolver.availability(of: project) {
    case .available: makeAvailableSlot(for: project)
    case .unavailable(let reason): .unavailable(Self.describe(reason))
    }
  }

  private func makeAvailableSlot(for project: RegisteredProject) -> ProjectSlot {
    let model = AppModel(project: project, dependencies: dependencies, notifier: notifier)
    model.run()
    return .available(model)
  }

  func updateWindowRegistry(_ updated: ProjectRegistry) {
    guard registry != updated else { return }
    let removed = Set(registry.windows.map(\.id)).subtracting(updated.windows.map(\.id))
    registry = updated
    for id in removed {
      navigator.projectWindows.removePreferences(for: id)
    }
    save()
  }

  private func save() {
    guard canSave, let store else { return }
    let snapshot = PersistedProjectRegistry(registry)
    // 直前の保存を待ってから書く (`AppModel.save()` と同じ理由)。
    let previous = pendingSave
    pendingSave = Task {
      await previous?.value
      do {
        try await store.save(snapshot)
      } catch {
        warning = "Project の一覧を保存できませんでした: \(error)"
      }
    }
  }

  private static func describe(_ reason: ProjectUnavailability) -> String {
    switch reason {
    case .unresolvable(let error): describe(error)
    case .replaced(let other): "別の repository を指しています (\(other.rawValue))"
    }
  }

  /// git の生の出力はメニューに載せきれないので1行に丸める。原文は `NSLog` に残す。
  private static func describe(_ error: GitProjectResolutionError) -> String {
    NSLog("[app] Project を解決できません: \(String(describing: error))")
    return switch error {
    case .directoryUnreachable: "ディレクトリへ到達できません"
    case .notARepository(_, .commandFailed(_, _, let stderr)):
      "Git repository として開けません: "
        + (stderr.split(separator: "\n").first.map(String.init) ?? "")
    case .notARepository: "Git repository として開けません"
    case .git(.binaryNotFound): "git が見つかりません"
    case .git: "git を実行できません"
    case .worktreeList, .malformedWorktreeList, .emptyWorktreeList,
      .unexpectedCommonDirectoryOutput:
      "git の出力を解釈できません"
    }
  }
}

enum ProjectAgentCommandSaveError: Equatable {
  case invalid(ProjectAgentCommandError)
  case cannotSave
}

func setProjectAgentCommand(
  _ input: String, of commonDirectory: WorktreeIdentity, canSave: Bool,
  registry: inout ProjectRegistry
) -> ProjectAgentCommandSaveError? {
  guard canSave else { return .cannotSave }
  switch ProjectAgentCommand.normalized(input) {
  case .success(let command):
    registry.setAgentCommand(command, of: commonDirectory)
    return nil
  case .failure(let error):
    return .invalid(error)
  }
}

extension RegisteredProject {
  var presentedName: String {
    masksName ? ProjectNameMask.masked(displayName) : displayName
  }

  /// 一覧の表示名。bare repository では `repo.git` のように bare ディレクトリ名になる。
  var displayName: String {
    URL(fileURLWithPath: directory).lastPathComponent
  }
}
