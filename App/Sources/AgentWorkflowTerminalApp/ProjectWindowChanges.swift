import TerminalCore

struct ProjectWindowChanges {
  struct Replacement: Equatable {
    let from: ProjectWindowID
    let to: ProjectWindowID
  }

  let closing: [ProjectWindowID]
  let replacement: Replacement?
}

func projectWindowChanges(
  open: [ProjectWindowID], visible: [ProjectWindowID]
) -> ProjectWindowChanges {
  let visibleIDs = Set(visible)
  let closing = open.filter { !visibleIDs.contains($0) }
  if closing.count == open.count, let source = closing.first, let destination = visible.first {
    return ProjectWindowChanges(
      closing: Array(closing.dropFirst()), replacement: .init(from: source, to: destination))
  }
  return ProjectWindowChanges(closing: closing, replacement: nil)
}

func projectWindowTitle(
  _ projects: [RegisteredProject], selectable: (WorktreeIdentity) -> Bool
) -> String {
  let names = projects.filter { selectable($0.commonDirectory) }.map(\.presentedName)
  return names.isEmpty ? "Agent Workflow Terminal" : names.joined(separator: "、")
}
