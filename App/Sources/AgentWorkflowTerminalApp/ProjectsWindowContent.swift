import AppKit
import SwiftUI
import TerminalCore

struct ProjectsWindowContent: View {
  @ObservedObject var projects: ProjectsModel
  let windowID: ProjectWindowID
  @AppStorage private var isSidebarOpen: Bool
  @AppStorage private var sidebarWidth: Double
  @State private var pendingAgentCommand: AgentCommandSheetItem?

  init(projects: ProjectsModel, windowID: ProjectWindowID) {
    self.projects = projects
    self.windowID = windowID
    _isSidebarOpen = AppStorage(
      wrappedValue: OverviewSidebarPreferences.defaultIsOpen,
      OverviewSidebarPreferences.isOpenKey(for: windowID))
    _sidebarWidth = AppStorage(
      wrappedValue: OverviewSidebarPreferences.defaultWidth,
      OverviewSidebarPreferences.widthKey(for: windowID))
  }

  private var sidebarOccupiedWidth: CGFloat {
    OverviewSidebarPreferences.occupiedWidth(isVisible: isSidebarOpen, width: sidebarWidth)
  }

  // Why not `.id(Project)` の内側: サイドバーを `ProjectView` の `.id` の内側や前後の分岐に置くと、
  // Project を切り替えるたびに作り直されてスクロール位置を失う。`.id` の外側で、`if` は HStack の
  // 先頭に固定し、開閉で右側の VStack (= 端末) の位置が変わって作り直されないようにする。
  //
  // サイドバーの開閉と幅の変更は、端末の領域を変えるので tmux の window の大きさを変える (§13)。
  var body: some View {
    let review = projects.unregisterReview(in: windowID)
    HStack(spacing: 0) {
      if isSidebarOpen {
        sidebar
      }
      mainColumn
    }
    .modifier(OverviewToolbarBand())
    .background {
      if let model = projects.selectedModel(in: windowID) {
        ProjectWindowExpansion(model: model, extraWidth: sidebarOccupiedWidth)
      } else {
        WindowExpansion(size: NSSize(width: 480 + sidebarOccupiedWidth, height: 320))
      }
    }
    .confirmationDialog(
      review?.title(in: projects.registry) ?? "",
      isPresented: Binding(
        get: { projects.unregisterReview(in: windowID) != nil },
        set: { isPresented in
          // 閉じたウィンドウの後片付けで、移動先に出す確認まで消えるのを防ぐ。
          guard !isPresented, let review,
            projects.navigator.projectWindows.window(for: windowID) != nil,
            projects.unregisterReview(in: windowID)?.id == review.id
          else { return }
          projects.dismissUnregister()
        }),
      titleVisibility: .visible,
      presenting: review
    ) { review in
      Button("キャンセル", role: .cancel) {}
      Button("登録だけ解除") { projects.unregister(review.project.commonDirectory) }
      Button("session とデータも削除して解除", role: .destructive) {
        Task { await projects.unregisterAndDelete(review) }
      }
    } message: { review in
      Text(review.message)
    }
    .sheet(item: $pendingAgentCommand) { item in
      ProjectAgentCommandSheet(project: item.project, projects: projects)
    }
  }

  private var mainColumn: some View {
    VStack(spacing: 0) {
      if let warning = projects.warning {
        WarningBar(text: warning) { projects.dismissWarning() }
        Divider()
      }
      content
    }
  }

  private var sidebar: some View {
    HStack(spacing: 0) {
      OverviewView(projects: projects, navigator: projects.navigator, windowID: windowID) {
        pendingAgentCommand = AgentCommandSheetItem(project: $0)
      }
      .frame(width: CGFloat(OverviewSidebarPreferences.clamped(sidebarWidth)))
      DrawerResizeHandle(
        width: CGFloat(OverviewSidebarPreferences.clamped(sidebarWidth)),
        growsRightward: true,
        accessibilityLabel: "Overview の幅",
        onWidthChange: { sidebarWidth = OverviewSidebarPreferences.clamped(Double($0)) },
        onDragEnd: { sidebarWidth = OverviewSidebarPreferences.clamped(Double($0)) }
      )
      .frame(width: CGFloat(OverviewSidebarPreferences.handleWidth))
    }
  }

  @ViewBuilder private var content: some View {
    if !projects.didLoad {
      ProgressView("登録済みの Project を読み込んでいます")
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    } else if let model = projects.selectedModel(in: windowID) {
      // ProjectViewSlot を opacity だけで切り替えると、前の Project の端末が破棄されず、
      // tmux client が attach したまま残る (設計書 §5.5)。
      ProjectViewSlot(
        store: projects.projectViewLeases,
        model: model,
        masksProjectName: projects.registry.project(model.project.commonDirectory)?.masksName
          ?? false
      )
      .id(model.project.commonDirectory)
    } else if projects.registry.projects.isEmpty {
      ContentUnavailableView {
        Label("Project が登録されていません", systemImage: "folder.badge.plus")
      } description: {
        Text("Git repository のフォルダを選んで登録してください。")
      } actions: {
        Button("Project を追加…") { chooseProjectDirectory(projects, in: windowID) }
      }
    } else {
      ContentUnavailableView(
        "選択できる Project がありません", systemImage: "exclamationmark.triangle",
        description: Text("登録済みの Project にはどれも到達できません。設定画面の「Project」から理由を確認してください。"))
    }
  }
}

private struct AgentCommandSheetItem: Identifiable {
  let project: RegisteredProject
  var id: WorktreeIdentity { project.commonDirectory }
}

private struct OverviewToolbarBand: ViewModifier {
  func body(content: Content) -> some View {
    // 項目の sharedBackgroundVisibility だけでは、sidebar の List 背景や境界線が
    // titlebar へ延びるのを防げない。内容の描画範囲と帯全体の背景を別々に固定する。
    content
      .clipped()
      .toolbarBackground(Color(nsColor: .windowBackgroundColor), for: .windowToolbar)
      .toolbarBackground(.visible, for: .windowToolbar)
  }
}

/// `NSOpenPanel` は選ばれた URL を返すだけで、repository root の抽出は `ProjectsModel` が git に
/// 問い合わせて行う (設計書 §16.1)。
@MainActor
func chooseProjectDirectory(_ projects: ProjectsModel, in windowID: ProjectWindowID) {
  let panel = NSOpenPanel()
  panel.canChooseDirectories = true
  panel.canChooseFiles = false
  panel.allowsMultipleSelection = false
  panel.prompt = "追加"
  panel.message = "登録する Git repository のフォルダを選んでください。"
  panel.begin { response in
    guard response == .OK, let url = panel.url else { return }
    Task { await projects.register(directory: url, in: windowID) }
  }
}
