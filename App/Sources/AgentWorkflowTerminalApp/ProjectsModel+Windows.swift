import Foundation
import TerminalCore

extension ProjectsModel {
  var lastUsedWindowID: ProjectWindowID {
    registry.windows.first?.id ?? .initial
  }

  var visibleProjectWindows: [ProjectWindow] {
    registry.visibleWindows(selectable: isSelectable)
  }

  var selectedModel: AppModel? {
    selectedModel(in: lastUsedWindowID)
  }

  var selectedProject: RegisteredProject? {
    registry.selection.flatMap(registry.project)
  }

  var availableModels: [AppModel] {
    registry.projects.compactMap { availableModel(for: $0.commonDirectory) }
  }

  func selectedModel(in id: ProjectWindowID) -> AppModel? {
    registry.window(id)?.selection.flatMap { availableModel(for: $0) }
  }

  func availableModels(in id: ProjectWindowID) -> [AppModel] {
    registry.projects(in: id).compactMap { availableModel(for: $0.commonDirectory) }
  }

  private func availableModel(for project: WorktreeIdentity) -> AppModel? {
    guard case .available(let model) = slots[project] else { return nil }
    return model
  }

  func select(_ project: WorktreeIdentity, bringToFront: Bool = true) {
    guard isSelectable(project), let id = registry.window(of: project) else { return }
    var updated = registry
    updated.select(project)
    updateWindowRegistry(updated)
    if bringToFront {
      navigator.presentProjectWindow(id)
    }
  }

  func useProjectWindow(_ id: ProjectWindowID) {
    guard id != lastUsedWindowID else { return }
    var updated = registry
    if updated.useWindow(id) {
      updateWindowRegistry(updated)
    }
  }

  func closeProjectWindow(_ id: ProjectWindowID) {
    guard registry.window(id) != nil else { return }
    var updated = registry
    if updated.closeWindow(id, selectable: isSelectable) {
      updateWindowRegistry(updated)
    }
  }

  func presentRegisteredProject(_ project: WorktreeIdentity) {
    guard didLoad else { return }
    navigator.projectWindows.reconcile { [weak self] in
      guard let self else { return }
      if isSelectable(project), let id = registry.window(of: project) {
        navigator.presentProjectWindow(id)
      } else {
        navigator.presentLastUsedWindow()
      }
    }
  }

  func unregisterWindow(for project: WorktreeIdentity) -> ProjectWindowID {
    unregisterConfirmationWindow(
      owner: registry.window(of: project), visible: visibleProjectWindows.map(\.id),
      lastUsed: lastUsedWindowID)
  }

  func unregisterReview(in id: ProjectWindowID) -> ProjectUnregisterReview? {
    guard let review = pendingUnregister, unregisterWindow(for: review.id) == id else {
      return nil
    }
    return review
  }

  func windowTitle(in id: ProjectWindowID) -> String {
    projectWindowTitle(registry.projects(in: id), selectable: isSelectable)
  }

  func canDetachProject(_ project: WorktreeIdentity) -> Bool {
    registry.canDetachProject(project, selectable: isSelectable)
  }

  func mergeDestinations(for project: WorktreeIdentity) -> [ProjectWindowID] {
    var destinations = Set(visibleProjectWindows.map(\.id))
    if let source = registry.window(of: project) {
      destinations.remove(source)
    }
    return registry.projects.compactMap { item in
      guard let id = registry.window(of: item.commonDirectory),
        destinations.remove(id) != nil
      else { return nil }
      return id
    }
  }

  func detachProject(_ project: WorktreeIdentity) {
    guard let source = registry.window(of: project) else { return }
    let destination = ProjectWindowID(rawValue: UUID().uuidString)
    var updated = registry
    guard updated.detachProject(project, to: destination, selectable: isSelectable) else { return }
    navigator.projectWindows.prepareDetachedWindow(destination, from: source)
    updateWindowRegistry(updated)
    presentMovedProject(project, in: destination)
  }

  func mergeProject(_ project: WorktreeIdentity, into destination: ProjectWindowID) {
    guard mergeDestinations(for: project).contains(destination) else { return }
    var updated = registry
    guard updated.mergeProject(project, into: destination, selectable: isSelectable) else {
      return
    }
    updateWindowRegistry(updated)
    navigator.projectWindows.reconcile { [weak self] in
      guard let self, registry.window(of: project) == destination else { return }
      presentMovedProject(project, in: destination)
    }
  }

  private func presentMovedProject(_ project: WorktreeIdentity, in id: ProjectWindowID) {
    navigator.presentProjectWindow(id)
    availableModel(for: project)?.paneObservations.requestTerminalFocus()
  }
}
