import AppKit
import TerminalCore

extension ProjectWindowID {
  static let pending = Self(rawValue: "pending")
}

@MainActor
final class ProjectWindowLedger: NSObject {
  static let sceneID = "project"

  private struct Entry {
    weak var window: NSWindow?
    let replaceID: @MainActor (ProjectWindowID) -> Void
    let removeContent: @MainActor () -> Void
  }

  weak var projects: ProjectsModel?
  private var entries: [ProjectWindowID: Entry] = [:]
  private var closingProgrammatically: Set<ProjectWindowID> = []
  private var detachedFrames: [ProjectWindowID: NSRect] = [:]
  private var restoringWindows: Set<ProjectWindowID> = []
  private var isTerminating = false

  init(center: NotificationCenter = .default) {
    super.init()
    center.addObserver(
      self, selector: #selector(didBecomeMain(_:)), name: NSWindow.didBecomeMainNotification,
      object: nil)
    center.addObserver(
      self, selector: #selector(willClose(_:)), name: NSWindow.willCloseNotification, object: nil)
    center.addObserver(
      self, selector: #selector(frameDidChange(_:)), name: NSWindow.didMoveNotification,
      object: nil)
    center.addObserver(
      self, selector: #selector(frameDidChange(_:)), name: NSWindow.didResizeNotification,
      object: nil)
    center.addObserver(
      self, selector: #selector(willTerminate(_:)),
      name: NSApplication.willTerminateNotification, object: nil)
  }

  func window(for id: ProjectWindowID) -> NSWindow? {
    entries[id]?.window
  }

  func contains(_ window: NSWindow) -> Bool {
    id(of: window) != nil
  }

  func capture(
    _ window: NSWindow, id: ProjectWindowID,
    replaceID: @escaping @MainActor (ProjectWindowID) -> Void,
    removeContent: @escaping @MainActor () -> Void
  ) {
    guard self.id(of: window) == nil else { return }
    // toolbar(removing: .title) が使えない macOS 14 でも、Window メニュー用の title は保持する。
    window.titleVisibility = .hidden
    entries[id] = Entry(window: window, replaceID: replaceID, removeContent: removeContent)
    guard id != .pending else {
      DispatchQueue.main.async { [weak self] in
        MainActor.assumeIsolated {
          self?.restore()
        }
      }
      return
    }

    restoreFrame(of: window, for: id)
    DispatchQueue.main.async { [weak self, weak window] in
      MainActor.assumeIsolated {
        guard let self, !self.isTerminating else { return }
        if self.restoringWindows.remove(id) != nil {
          // SwiftUI が各ウィンドウを取り込む順によって MRU が変わらないよう、復元完了まで記録を待つ。
          if self.restoringWindows.isEmpty, let front = self.projects?.lastUsedWindowID {
            self.window(for: front)?.makeKeyAndOrderFront(nil)
          }
        } else if let window, self.entries[id]?.window === window, window.isMainWindow {
          self.recordUse(of: window)
        }
      }
    }
  }

  func restore() {
    guard !isTerminating, let projects, projects.didLoad,
      let openWindow = projects.navigator.openWindow,
      window(for: .pending) != nil
    else { return }
    let ids = projects.visibleProjectWindows.map(\.id)
    guard let last = ids.last else { return }
    let remaining = ids.dropLast().reversed()
    restoringWindows = Set(remaining)
    replaceID(from: .pending, to: last)
    for id in remaining {
      openWindow(id: Self.sceneID, value: id)
    }
  }

  func reconcile(then completion: @escaping @MainActor () -> Void = {}) {
    // 確認ダイアログのボタンから同期的に閉じると、ダイアログを片付ける途中で親が消える。
    DispatchQueue.main.async { [weak self] in
      MainActor.assumeIsolated {
        guard let self, !self.isTerminating else { return }
        self.applyWindowChanges()
        completion()
      }
    }
  }

  private func applyWindowChanges() {
    guard let projects else { return }
    let open = entries.keys.filter { $0 != .pending && entries[$0]?.window != nil }
      .sorted { $0.rawValue < $1.rawValue }
    let visible = projects.visibleProjectWindows.map(\.id)
    let changes = projectWindowChanges(open: open, visible: visible)
    if let replacement = changes.replacement {
      replaceID(from: replacement.from, to: replacement.to)
    }
    for id in changes.closing {
      guard let window = window(for: id) else { continue }
      closingProgrammatically.insert(id)
      window.close()
    }
  }

  private func replaceID(from source: ProjectWindowID, to destination: ProjectWindowID) {
    guard let entry = entries.removeValue(forKey: source), let window = entry.window else { return }
    entries[destination] = entry
    entry.replaceID(destination)
    restoreFrame(of: window, for: destination)
  }

  private func id(of window: NSWindow) -> ProjectWindowID? {
    entries.first { $0.value.window === window }?.key
  }

  @objc private func didBecomeMain(_ notification: Notification) {
    guard let window = notification.object as? NSWindow else { return }
    recordUse(of: window)
  }

  private func recordUse(of window: NSWindow) {
    guard !isTerminating, restoringWindows.isEmpty,
      let id = id(of: window), id != .pending,
      let projects, id != projects.lastUsedWindowID
    else { return }
    if projects.visibleProjectWindows.contains(where: { $0.id == id }) {
      projects.useProjectWindow(id)
    }
  }

  @objc private func willClose(_ notification: Notification) {
    guard let window = notification.object as? NSWindow, let id = id(of: window),
      let entry = entries.removeValue(forKey: id)
    else { return }
    let programmatic = closingProgrammatically.remove(id) != nil
    // WindowGroup は close だけでは representable を破棄せず、tmux client が残る (段階0の計測)。
    entry.removeContent()
    guard !isTerminating, !programmatic, id != .pending else { return }
    projects?.closeProjectWindow(id)
  }

  @objc private func willTerminate(_ notification: Notification) {
    isTerminating = true
  }

  func prepareDetachedWindow(_ destination: ProjectWindowID, from source: ProjectWindowID) {
    let defaults = UserDefaults.standard
    let sourceIsOpenKey = OverviewSidebarPreferences.isOpenKey(for: source)
    let sourceWidthKey = OverviewSidebarPreferences.widthKey(for: source)
    defaults.set(
      defaults.object(forKey: sourceIsOpenKey),
      forKey: OverviewSidebarPreferences.isOpenKey(for: destination))
    defaults.set(
      defaults.object(forKey: sourceWidthKey),
      forKey: OverviewSidebarPreferences.widthKey(for: destination))

    guard let window = window(for: source), !window.styleMask.contains(.fullScreen) else { return }
    var frame = window.frame.offsetBy(dx: 24, dy: -24)
    if let visible = window.screen?.visibleFrame {
      frame.origin.x = max(visible.minX, min(frame.minX, visible.maxX - frame.width))
      frame.origin.y = max(visible.minY, min(frame.minY, visible.maxY - frame.height))
    }
    detachedFrames[destination] = frame
  }

  func removePreferences(for id: ProjectWindowID) {
    detachedFrames[id] = nil
    let defaults = UserDefaults.standard
    defaults.removeObject(forKey: frameKey(for: id))
    defaults.removeObject(forKey: OverviewSidebarPreferences.isOpenKey(for: id))
    defaults.removeObject(forKey: OverviewSidebarPreferences.widthKey(for: id))
    if id == .initial {
      NSWindow.removeFrame(usingName: "main")
    }
  }

  private func restoreFrame(of window: NSWindow, for id: ProjectWindowID) {
    let defaults = UserDefaults.standard
    if let frame = detachedFrames.removeValue(forKey: id) {
      window.setFrame(frame, display: false)
    } else if let descriptor = defaults.string(forKey: frameKey(for: id)) {
      // SwiftUI のウィンドウでは saveFrame(usingName:) が保存しない (段階0の計測)。
      window.setFrame(from: descriptor)
    } else if id == .initial {
      _ = window.setFrameUsingName("main")
    }
    saveFrame(of: window, for: id)
  }

  private func frameKey(for id: ProjectWindowID) -> String {
    "projectWindow.frame.\(id.rawValue)"
  }

  @objc private func frameDidChange(_ notification: Notification) {
    guard let window = notification.object as? NSWindow,
      let id = id(of: window)
    else { return }
    saveFrame(of: window, for: id)
  }

  private func saveFrame(of window: NSWindow, for id: ProjectWindowID) {
    guard id != .pending, !isTerminating, !window.styleMask.contains(.fullScreen),
      projects?.registry.window(id) != nil
    else { return }
    UserDefaults.standard.set(window.frameDescriptor, forKey: frameKey(for: id))
  }
}
