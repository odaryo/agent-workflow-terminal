import Foundation
import TerminalCore
import Testing

@Suite("Project のウィンドウ所属の保存と復元 (設計書 §16.1)")
struct ProjectWindowPersistenceTests {
  private let second = ProjectWindowID(rawValue: "second")
  private let third = ProjectWindowID(rawValue: "third")

  private func project(_ name: String) throws -> RegisteredProject {
    RegisteredProject(
      commonDirectory: try #require(WorktreeIdentity(rawValue: "/\(name)/.git")),
      directory: "/\(name)"
    )
  }

  private func decode(_ json: String) throws -> PersistedProjectRegistry {
    try JSONDecoder().decode(PersistedProjectRegistry.self, from: Data(json.utf8))
  }

  @Test("複数ウィンドウを使用順で保存し、所属は全体順、未選択のキーは省略する")
  func savesWindowUsageOrderMembershipAndSelection() throws {
    let alpha = try project("alpha")
    let beta = try project("beta")
    let gamma = try project("gamma")
    var registry = ProjectRegistry()
    registry.register(alpha)
    registry.register(beta)
    registry.register(gamma)
    let didDetach = registry.detachProject(beta.commonDirectory, to: second) { _ in true }
    #expect(didDetach)
    let didReorder = registry.moveProject(gamma.commonDirectory, to: 0)
    #expect(didReorder)
    registry.reselect { $0 == beta.commonDirectory }

    let persisted = PersistedProjectRegistry(registry)
    let data = try JSONEncoder().encode(persisted)
    let json = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
    let windows = try #require(json["windows"] as? [[String: Any]])

    #expect(json["schemaVersion"] as? Int == 1)
    #expect(json["selection"] as? String == "/beta/.git")
    #expect(windows.map { $0["id"] as? String } == ["second", "initial"])
    #expect(
      windows.map { $0["projects"] as? [String] } == [
        ["/beta/.git"], ["/gamma/.git", "/alpha/.git"],
      ])
    #expect(windows.map { $0["selection"] as? String } == ["/beta/.git", nil])
    #expect(windows.last?["selection"] == nil)
  }

  @Test("使ったウィンドウだけが先頭へ移り、initial が先頭でも分け方を保存して復元する")
  func roundTripsSplitAfterUsingInitialWindow() throws {
    var registry = ProjectRegistry()
    for name in ["alpha", "beta", "gamma"] {
      registry.register(try project(name))
    }
    registry.detachProject(try project("beta").commonDirectory, to: second) { _ in true }
    registry.detachProject(try project("gamma").commonDirectory, to: third) { _ in true }

    registry.useWindow(.initial)

    #expect(registry.windows.map(\.id) == [.initial, third, second])
    #expect(ProjectRegistry(restoring: PersistedProjectRegistry(registry)) == registry)
  }

  @Test("initial だけなら windows キーを省く")
  func omitsInitialWindow() throws {
    let alpha = try project("alpha")
    var registry = ProjectRegistry()
    registry.register(alpha)

    let persisted = PersistedProjectRegistry(registry)
    let data = try JSONEncoder().encode(persisted)
    let json = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])

    #expect(persisted.windows == nil)
    #expect(json["windows"] == nil)
    #expect(json["schemaVersion"] as? Int == 1)
    #expect(json["selection"] as? String == "/alpha/.git")
  }

  @Test("initial 以外は1枚だけでも ID と所属を保存する")
  func savesSingleNonInitialWindow() throws {
    let alpha = try project("alpha")
    let persisted = try decode(
      """
      {
        "schemaVersion": 1,
        "projects": [{"commonDirectory": "/alpha/.git", "directory": "/alpha"}],
        "windows": [{"id": "second", "projects": ["/alpha/.git"], "selection": "/alpha/.git"}]
      }
      """
    )
    let registry = ProjectRegistry(restoring: persisted)

    let saved = PersistedProjectRegistry(registry)
    let decoded = try JSONDecoder().decode(
      PersistedProjectRegistry.self, from: JSONEncoder().encode(saved))

    let window = PersistedProjectWindow(
      id: second, projects: [alpha.commonDirectory], selection: alpha.commonDirectory)
    #expect(decoded.windows == [window])
    #expect(decoded.selection == alpha.commonDirectory)
  }

  @Test("windows が省略か空なら全 Project と従来の選択を initial に復元する", arguments: [false, true])
  func restoresLegacyOrEmptyWindows(hasEmptyWindows: Bool) throws {
    let alpha = try project("alpha")
    let beta = try project("beta")
    let windows = hasEmptyWindows ? #", "windows": []"# : ""
    let persisted = try decode(
      """
      {
        "schemaVersion": 1,
        "projects": [
          {"commonDirectory": "/alpha/.git", "directory": "/alpha"},
          {"commonDirectory": "/beta/.git", "directory": "/beta"}
        ],
        "selection": "/beta/.git"\(windows)
      }
      """
    )

    let registry = ProjectRegistry(restoring: persisted)

    #expect(registry.windows.map(\.id) == [.initial])
    #expect(registry.projects(in: .initial) == [alpha, beta])
    #expect(registry.window(of: alpha.commonDirectory) == .initial)
    #expect(registry.window(.initial)?.selection == beta.commonDirectory)
    #expect(registry.selection == beta.commonDirectory)
  }

  @Test("復元は重複 ID と空窓を捨て、重複所属を先着優先にして未所属を先頭へ入れる")
  func normalizesMalformedWindowMembershipInOrder() throws {
    let orphan = try project("orphan")
    let alpha = try project("alpha")
    let beta = try project("beta")
    let gamma = try project("gamma")
    let unlisted = try project("unlisted")
    let persisted = try decode(
      """
      {
        "schemaVersion": 1,
        "projects": [
          {"commonDirectory": "/orphan/.git", "directory": "/orphan"},
          {"commonDirectory": "/alpha/.git", "directory": "/alpha"},
          {"commonDirectory": "/beta/.git", "directory": "/beta"},
          {"commonDirectory": "/gamma/.git", "directory": "/gamma"},
          {"commonDirectory": "/unlisted/.git", "directory": "/unlisted"}
        ],
        "selection": "/gamma/.git",
        "windows": [
          {"id": "initial", "projects": ["/unknown/.git"]},
          {"id": "second", "projects": ["/gamma/.git", "/alpha/.git", "/unknown/.git"]},
          {"id": "second", "projects": ["/orphan/.git", "/beta/.git"], "selection": "/alpha/.git"},
          {"id": "third", "projects": ["/alpha/.git", "/beta/.git"], "selection": "/alpha/.git"},
          {"id": "empty", "projects": ["/gamma/.git"]}
        ]
      }
      """
    )

    let registry = ProjectRegistry(restoring: persisted)

    #expect(registry.windows.map(\.id) == [second, third])
    #expect(registry.projects == [orphan, alpha, beta, gamma, unlisted])
    #expect(registry.projects(in: second) == [orphan, alpha, gamma, unlisted])
    #expect(registry.projects(in: third) == [beta])
    #expect(registry.selection == orphan.commonDirectory)
    #expect(registry.window(third)?.selection == beta.commonDirectory)
  }

  @Test("すべてのウィンドウが空なら先頭の ID を保つ", arguments: [false, true])
  func keepsFirstWindowWhenAllMembershipsAreEmpty(hasOrphan: Bool) throws {
    let alpha = try project("alpha")
    let persisted = PersistedProjectRegistry(
      projects: hasOrphan ? [PersistedRegisteredProject(alpha)] : [],
      selection: nil,
      windows: [
        PersistedProjectWindow(id: second, projects: [], selection: nil),
        PersistedProjectWindow(id: third, projects: [], selection: nil),
      ]
    )

    let registry = ProjectRegistry(restoring: persisted)

    #expect(registry.windows.map(\.id) == [second])
    #expect(registry.projects(in: second) == (hasOrphan ? [alpha] : []))
    #expect(registry.selection == (hasOrphan ? alpha.commonDirectory : nil))
  }

  @Test("復元は有効なウィンドウ内選択を保ち、実在しない選択は全体順の先頭へ直す")
  func restoresValidLocalSelectionAndRepairsUnknownSelection() throws {
    let alpha = try project("alpha")
    let beta = try project("beta")
    let gamma = try project("gamma")
    let delta = try project("delta")
    let unknown = try project("unknown")
    let persisted = PersistedProjectRegistry(
      projects: [alpha, beta, gamma, delta].map(PersistedRegisteredProject.init),
      selection: alpha.commonDirectory,
      windows: [
        PersistedProjectWindow(
          id: second, projects: [alpha.commonDirectory, gamma.commonDirectory],
          selection: gamma.commonDirectory
        ),
        PersistedProjectWindow(
          id: .initial, projects: [delta.commonDirectory, beta.commonDirectory],
          selection: unknown.commonDirectory
        ),
      ]
    )

    let registry = ProjectRegistry(restoring: persisted)

    #expect(registry.windows.map(\.id) == [second, .initial])
    #expect(registry.selection == gamma.commonDirectory)
    #expect(registry.window(.initial)?.selection == beta.commonDirectory)
  }
}
