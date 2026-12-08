import AppKit
import SwiftUI
import TerminalCore

struct ProjectViewLeases {
  private var queues: [WorktreeIdentity: [UUID]] = [:]

  func holds(_ token: UUID, for project: WorktreeIdentity) -> Bool {
    queues[project]?.first == token
  }

  mutating func enqueue(_ token: UUID, for project: WorktreeIdentity) {
    queues[project, default: []].append(token)
  }

  mutating func remove(_ token: UUID, for project: WorktreeIdentity) {
    guard var queue = queues[project], let index = queue.firstIndex(of: token) else { return }
    queue.remove(at: index)
    queues[project] = queue.isEmpty ? nil : queue
  }
}

@MainActor
final class ProjectViewLeaseStore: ObservableObject {
  @Published private(set) var leases = ProjectViewLeases()

  func enqueue(_ token: UUID, for project: WorktreeIdentity) {
    leases.enqueue(token, for: project)
  }

  func remove(_ token: UUID, for project: WorktreeIdentity) {
    leases.remove(token, for: project)
  }
}

struct ProjectViewSlot: View {
  @ObservedObject var store: ProjectViewLeaseStore
  let model: AppModel
  let masksProjectName: Bool
  @State private var token = UUID()

  var body: some View {
    let project = model.project.commonDirectory
    ZStack {
      if store.leases.holds(token, for: project) {
        ProjectView(model: model, masksProjectName: masksProjectName)
      } else {
        Color.clear
      }
    }
    .background { LeaseView(store: store, project: project, token: token).allowsHitTesting(false) }
  }
}

private struct LeaseView: NSViewRepresentable {
  let store: ProjectViewLeaseStore
  let project: WorktreeIdentity
  let token: UUID

  struct Coordinator: Sendable {
    let store: ProjectViewLeaseStore
    let project: WorktreeIdentity
    let token: UUID
  }

  func makeCoordinator() -> Coordinator {
    Coordinator(store: store, project: project, token: token)
  }

  func makeNSView(context: Context) -> NSView {
    let lease = context.coordinator
    DispatchQueue.main.async {
      MainActor.assumeIsolated {
        lease.store.enqueue(lease.token, for: lease.project)
      }
    }
    return NSView(frame: .zero)
  }

  func updateNSView(_ view: NSView, context: Context) {}

  static func dismantleNSView(_ view: NSView, coordinator: Coordinator) {
    // 同じ描画更新で端末が破棄される前に次の slot を描画すると、同一 session に2 client つく。
    DispatchQueue.main.async {
      MainActor.assumeIsolated {
        coordinator.store.remove(coordinator.token, for: coordinator.project)
      }
    }
  }
}
