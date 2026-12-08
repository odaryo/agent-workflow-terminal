import AppKit
import SwiftUI
import TerminalCore

struct ProjectWindowRoot: View {
  @ObservedObject var projects: ProjectsModel
  @Binding var id: ProjectWindowID
  @Environment(\.openWindow) private var openWindow
  @State private var isClosed = false

  var body: some View {
    let windowID = $id
    let closed = $isClosed
    ZStack {
      if !isClosed {
        ProjectsWindowContent(projects: projects, windowID: id)
          .id(id)
      }
    }
    .navigationTitle(projects.windowTitle(in: id))
    .background {
      ProjectWindowCapture { window in
        guard !isClosed else { return }
        projects.navigator.openWindow = openWindow
        projects.navigator.projectWindows.capture(
          window, id: id, replaceID: { windowID.wrappedValue = $0 },
          removeContent: { closed.wrappedValue = true })
      }
    }
    .task { projects.start() }
    .onAppear {
      isClosed = false
      projects.startGlobalHotKey()
    }
    .onChange(of: projects.didLoad, initial: true) {
      projects.navigator.projectWindows.restore()
    }
  }
}

private struct ProjectWindowCapture: NSViewRepresentable {
  let capture: @MainActor (NSWindow) -> Void

  func makeNSView(context: Context) -> CaptureView {
    let view = CaptureView(frame: .zero)
    view.capture = capture
    return view
  }

  func updateNSView(_ view: CaptureView, context: Context) {
    view.capture = capture
    view.captureWindow()
  }

  @MainActor
  final class CaptureView: NSView {
    var capture: (@MainActor (NSWindow) -> Void)?

    override func viewDidMoveToWindow() {
      super.viewDidMoveToWindow()
      captureWindow()
    }

    func captureWindow() {
      if let window {
        capture?(window)
      }
    }
  }
}
