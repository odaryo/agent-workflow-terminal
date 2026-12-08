import Foundation
import TerminalCore
import Testing

@testable import AgentWorkflowTerminalApp

@Suite("§5.5 Project の端末を出す順番")
struct ProjectViewLeasesTests {
  @Test("先頭の slot が抜けたときだけ次の slot が端末を出せる")
  func grantsInArrivalOrder() throws {
    let project = try #require(WorktreeIdentity(rawValue: "/repo/.git"))
    var leases = ProjectViewLeases()
    let first = UUID()
    let second = UUID()
    let third = UUID()
    leases.enqueue(first, for: project)
    leases.enqueue(second, for: project)
    leases.enqueue(third, for: project)

    #expect(leases.holds(first, for: project))
    #expect(!leases.holds(second, for: project))
    leases.remove(third, for: project)
    #expect(leases.holds(first, for: project))

    leases.remove(first, for: project)
    #expect(leases.holds(second, for: project))
    leases.remove(first, for: project)
    #expect(leases.holds(second, for: project))
    leases.remove(second, for: project)
    #expect(!leases.holds(third, for: project))
  }

  @Test("別の Project の slot は互いに待たない")
  func grantsIndependently() throws {
    let project = try #require(WorktreeIdentity(rawValue: "/repo/.git"))
    let other = try #require(WorktreeIdentity(rawValue: "/other/.git"))
    var leases = ProjectViewLeases()
    let first = UUID()
    let second = UUID()
    leases.enqueue(first, for: project)
    leases.enqueue(second, for: other)

    #expect(leases.holds(first, for: project))
    #expect(leases.holds(second, for: other))
  }
}
