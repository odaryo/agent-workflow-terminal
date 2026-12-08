/// Terminal に登録された1つの Git repository (設計書 §2.2)。
public struct RegisteredProject: Sendable, Hashable {
  /// Project の同一性。git common dir の絶対パスで、Project Root の安定 ID そのもの (設計書 §3.5)。
  /// 同じ repository を main worktree・linked worktree・サブディレクトリのどこから選んでも同じ値に
  /// なる (git 2.50.1 実測)。
  public let commonDirectory: WorktreeIdentity
  /// worktree 検出の起点。main worktree の作業ツリー、bare repository ではその bare ディレクトリ
  /// (設計書 §2.3)。`git worktree list` が返したパスをそのまま持ち、正規化しない
  /// (`WorktreeIdentity` と同じ理由)。
  public let directory: String
  public var agentCommand: String?
  public var masksName: Bool

  public init(
    commonDirectory: WorktreeIdentity, directory: String, agentCommand: String? = nil,
    masksName: Bool = false
  ) {
    self.commonDirectory = commonDirectory
    self.directory = directory
    self.agentCommand = agentCommand
    self.masksName = masksName
  }
}

public enum ProjectRegistration: Sendable, Equatable {
  case added
  case alreadyRegistered
}

public struct ProjectWindowID: RawRepresentable, Sendable, Hashable, Codable {
  public static let initial = Self(rawValue: "initial")

  public let rawValue: String

  public init(rawValue: String) {
    self.rawValue = rawValue
  }
}

public struct ProjectWindow: Sendable, Hashable, Identifiable {
  public let id: ProjectWindowID
  public fileprivate(set) var selection: WorktreeIdentity?
}

/// 同じ tmux session に複数の client が attach すると表示が縮むため、Project は1枚だけに属する
/// (設計書 §5.5)。一時的に到達できない Project も、復帰時に登録し直さずに済むよう所属を保つ。
public struct ProjectRegistry: Sendable, Hashable {
  /// ユーザーが並べ替えた順 (設計書 §13)。
  public private(set) var projects: [RegisteredProject] = []
  /// 最後に使った順 (先頭が最後に使ったもの) で、画面の並び順ではない。空にならない。到達できない Project
  /// だけのウィンドウも含むので、画面に出すものは `visibleWindows(selectable:)` で得る。
  public private(set) var windows: [ProjectWindow] = [ProjectWindow(id: .initial, selection: nil)]
  private var memberships: [WorktreeIdentity: ProjectWindowID] = [:]

  /// 先頭のウィンドウが空か、到達可能性の確認で未選択になっている場合は `nil`。
  public var selection: WorktreeIdentity? {
    windows.first?.selection
  }

  public init() {}

  public init(restoring persisted: PersistedProjectRegistry) {
    var unassigned = Set<WorktreeIdentity>()
    for project in persisted.projects where unassigned.insert(project.commonDirectory).inserted {
      projects.append(RegisteredProject(project))
    }

    let savedWindows = persisted.windows ?? []
    var seen = Set<ProjectWindowID>()
    var restored: [ProjectWindow] = []
    for record in savedWindows where seen.insert(record.id).inserted {
      let assigned = record.projects.filter { unassigned.remove($0) != nil }
      guard !assigned.isEmpty else { continue }
      for identity in assigned {
        memberships[identity] = record.id
      }
      restored.append(ProjectWindow(id: record.id, selection: record.selection))
    }

    if restored.isEmpty {
      let id = savedWindows.first?.id ?? .initial
      let selection = savedWindows.isEmpty ? persisted.selection : savedWindows.first?.selection
      restored.append(ProjectWindow(id: id, selection: selection))
    }
    windows = restored
    for identity in unassigned {
      memberships[identity] = windows[0].id
    }
    reselect { _ in true }
  }

  public func project(_ commonDirectory: WorktreeIdentity) -> RegisteredProject? {
    projects.first { $0.commonDirectory == commonDirectory }
  }

  @discardableResult
  public mutating func setAgentCommand(
    _ command: String?, of commonDirectory: WorktreeIdentity
  ) -> Bool {
    guard let index = projects.firstIndex(where: { $0.commonDirectory == commonDirectory }) else {
      return false
    }
    projects[index].agentCommand = command
    return true
  }

  @discardableResult
  public mutating func setMasksName(
    _ masksName: Bool, of commonDirectory: WorktreeIdentity
  ) -> Bool {
    guard let index = projects.firstIndex(where: { $0.commonDirectory == commonDirectory }) else {
      return false
    }
    projects[index].masksName = masksName
    return true
  }

  /// 重複のときは既存の Project を所属・設定ごと保つ。解決を待つ間に指定先が閉じた場合も登録できる。
  @discardableResult
  public mutating func register(
    _ project: RegisteredProject, in destination: ProjectWindowID? = nil
  ) -> ProjectRegistration {
    let identity = project.commonDirectory
    if select(identity) { return .alreadyRegistered }

    let id = destination.flatMap { window($0)?.id } ?? windows[0].id
    projects.append(project)
    memberships[identity] = id
    select(identity)
    return .added
  }

  /// destination は移動後の index。SwiftUI の onMove の削除前オフセットではない。
  @discardableResult
  public mutating func moveProject(
    _ commonDirectory: WorktreeIdentity, to destination: Int
  ) -> Bool {
    guard projects.indices.contains(destination),
      let source = projects.firstIndex(where: { $0.commonDirectory == commonDirectory }),
      source != destination
    else { return false }
    let project = projects.remove(at: source)
    projects.insert(project, at: destination)
    return true
  }

  /// 一覧から外すだけで、repository と tmux session には触れない (設計書 §16.1)。
  public mutating func unregister(_ commonDirectory: WorktreeIdentity) {
    guard let source = memberships.removeValue(forKey: commonDirectory) else { return }
    projects.removeAll { $0.commonDirectory == commonDirectory }
    repairSource(source, removing: commonDirectory) { _ in true }
  }

  @discardableResult
  public mutating func select(_ commonDirectory: WorktreeIdentity) -> Bool {
    guard let id = window(of: commonDirectory) else { return false }
    useWindow(id)
    windows[0].selection = commonDirectory
    return true
  }

  public mutating func reselect(selectable: (WorktreeIdentity) -> Bool) {
    for index in windows.indices {
      let window = windows[index]
      if let selection = window.selection, memberships[selection] == window.id,
        selectable(selection)
      {
        continue
      }
      windows[index].selection = firstSelectableProject(in: window.id, selectable: selectable)
    }
    if let id = windows.first(where: { $0.selection != nil })?.id {
      useWindow(id)
    }
  }

  /// 設計書 §5.4 / §5.5 / §13。選択中以外に選べる候補がなければ `nil`。
  public func adjacentSelection(
    forward: Bool, selectable: (WorktreeIdentity) -> Bool
  ) -> WorktreeIdentity? {
    let candidates = projects(in: windows[0].id)
    guard let selection,
      let currentIndex = candidates.firstIndex(where: { $0.commonDirectory == selection })
    else {
      let candidate =
        forward
        ? candidates.first { selectable($0.commonDirectory) }
        : candidates.last { selectable($0.commonDirectory) }
      return candidate?.commonDirectory
    }

    var index = currentIndex
    for _ in 1..<candidates.count {
      if forward {
        index = index + 1 < candidates.count ? index + 1 : 0
      } else {
        index = index > 0 ? index - 1 : candidates.count - 1
      }
      let candidate = candidates[index].commonDirectory
      if selectable(candidate) { return candidate }
    }
    return nil
  }

  public func window(_ id: ProjectWindowID) -> ProjectWindow? {
    windows.first { $0.id == id }
  }

  public func window(of commonDirectory: WorktreeIdentity) -> ProjectWindowID? {
    memberships[commonDirectory]
  }

  public func projects(in id: ProjectWindowID) -> [RegisteredProject] {
    projects.filter { memberships[$0.commonDirectory] == id }
  }

  public func visibleWindows(selectable: (WorktreeIdentity) -> Bool) -> [ProjectWindow] {
    let visible = windows.filter {
      firstSelectableProject(in: $0.id, selectable: selectable) != nil
    }
    return visible.isEmpty ? [windows[0]] : visible
  }

  public func canDetachProject(
    _ commonDirectory: WorktreeIdentity, selectable: (WorktreeIdentity) -> Bool
  ) -> Bool {
    guard let source = window(of: commonDirectory), selectable(commonDirectory) else {
      return false
    }
    return firstSelectableProject(in: source) {
      $0 != commonDirectory && selectable($0)
    } != nil
  }

  @discardableResult
  public mutating func detachProject(
    _ commonDirectory: WorktreeIdentity, to newWindow: ProjectWindowID,
    selectable: (WorktreeIdentity) -> Bool
  ) -> Bool {
    guard window(newWindow) == nil,
      canDetachProject(commonDirectory, selectable: selectable),
      let source = window(of: commonDirectory)
    else { return false }

    windows.append(ProjectWindow(id: newWindow, selection: nil))
    transferProject(commonDirectory, from: source, to: newWindow, selectable: selectable)
    return true
  }

  @discardableResult
  public mutating func mergeProject(
    _ commonDirectory: WorktreeIdentity, into destination: ProjectWindowID,
    selectable: (WorktreeIdentity) -> Bool
  ) -> Bool {
    guard let source = window(of: commonDirectory), source != destination,
      window(destination) != nil, selectable(commonDirectory)
    else { return false }

    transferProject(commonDirectory, from: source, to: destination, selectable: selectable)
    return true
  }

  @discardableResult
  public mutating func closeWindow(
    _ id: ProjectWindowID, selectable: (WorktreeIdentity) -> Bool
  ) -> Bool {
    // 非表示のウィンドウへ移すと、移した Project を見失うため。
    guard let index = windows.firstIndex(where: { $0.id == id }),
      let destination = windows.first(where: {
        $0.id != id && firstSelectableProject(in: $0.id, selectable: selectable) != nil
      })
    else { return false }

    for project in projects(in: id) {
      memberships[project.commonDirectory] = destination.id
    }
    windows.remove(at: index)
    useWindow(destination.id)
    return true
  }

  @discardableResult
  public mutating func useWindow(_ id: ProjectWindowID) -> Bool {
    guard let index = windows.firstIndex(where: { $0.id == id }), index != 0 else {
      return false
    }
    let window = windows.remove(at: index)
    windows.insert(window, at: 0)
    return true
  }

  private func firstSelectableProject(
    in id: ProjectWindowID, selectable: (WorktreeIdentity) -> Bool
  ) -> WorktreeIdentity? {
    projects.first {
      memberships[$0.commonDirectory] == id && selectable($0.commonDirectory)
    }?.commonDirectory
  }

  private mutating func transferProject(
    _ identity: WorktreeIdentity, from source: ProjectWindowID, to destination: ProjectWindowID,
    selectable: (WorktreeIdentity) -> Bool
  ) {
    memberships[identity] = destination
    repairSource(source, removing: identity, selectable: selectable)
    select(identity)
  }

  private mutating func repairSource(
    _ id: ProjectWindowID, removing identity: WorktreeIdentity,
    selectable: (WorktreeIdentity) -> Bool
  ) {
    guard let index = windows.firstIndex(where: { $0.id == id }) else { return }
    if windows.count > 1, !memberships.values.contains(id) {
      windows.remove(at: index)
    } else if windows[index].selection == identity {
      windows[index].selection = firstSelectableProject(in: id, selectable: selectable)
    }
  }
}

/// ディスク上の表現。ドメイン型を直接 `Codable` にしないのは `PersistedWorktreeInventory` と同じ理由
/// (フィールド名が保存形式に固定される)。
public struct PersistedProjectRegistry: Sendable, Hashable, Codable {
  public static let currentSchemaVersion = 1

  /// 未知の値を読んだときの扱いは復号側の責務。この型は読んだ値をそのまま持つ。
  public let schemaVersion: Int
  public let projects: [PersistedRegisteredProject]
  public let selection: WorktreeIdentity?
  public let windows: [PersistedProjectWindow]?

  public init(
    schemaVersion: Int = Self.currentSchemaVersion,
    projects: [PersistedRegisteredProject],
    selection: WorktreeIdentity?,
    windows: [PersistedProjectWindow]? = nil
  ) {
    self.schemaVersion = schemaVersion
    self.projects = projects
    self.selection = selection
    self.windows = windows
  }

  public init(_ registry: ProjectRegistry) {
    let windows: [PersistedProjectWindow]?
    if registry.windows.count == 1, registry.windows.first?.id == .initial {
      windows = nil
    } else {
      windows = registry.windows.map { window in
        PersistedProjectWindow(
          id: window.id, projects: registry.projects(in: window.id).map(\.commonDirectory),
          selection: window.selection)
      }
    }
    self.init(
      projects: registry.projects.map(PersistedRegisteredProject.init),
      selection: registry.selection,
      windows: windows
    )
  }
}

public struct PersistedProjectWindow: Sendable, Hashable, Codable {
  public let id: ProjectWindowID
  public let projects: [WorktreeIdentity]
  public let selection: WorktreeIdentity?

  public init(id: ProjectWindowID, projects: [WorktreeIdentity], selection: WorktreeIdentity?) {
    self.id = id
    self.projects = projects
    self.selection = selection
  }
}

public struct PersistedRegisteredProject: Sendable, Hashable, Codable {
  public let commonDirectory: WorktreeIdentity
  public let directory: String
  public let agentCommand: String?
  public let masksName: Bool?

  public init(
    commonDirectory: WorktreeIdentity, directory: String, agentCommand: String? = nil,
    masksName: Bool? = nil
  ) {
    self.commonDirectory = commonDirectory
    self.directory = directory
    self.agentCommand = agentCommand
    self.masksName = masksName
  }

  public init(_ project: RegisteredProject) {
    self.init(
      commonDirectory: project.commonDirectory, directory: project.directory,
      agentCommand: project.agentCommand, masksName: project.masksName ? true : nil
    )
  }
}

extension RegisteredProject {
  init(_ persisted: PersistedRegisteredProject) {
    self.init(
      commonDirectory: persisted.commonDirectory, directory: persisted.directory,
      agentCommand: persisted.agentCommand, masksName: persisted.masksName ?? false
    )
  }
}
