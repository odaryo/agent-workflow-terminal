import Foundation
import TerminalCore

enum OverviewProjectPreferences {
  static let collapsedProjectsKey = "overview.collapsedProjects"

  static func collapsedProjects(storedValue: String) -> Set<String> {
    let data = Data(storedValue.utf8)
    return Set((try? JSONDecoder().decode([String].self, from: data)) ?? [])
  }

  static func storedValue(for collapsedProjects: Set<String>) -> String? {
    guard let data = try? JSONEncoder().encode(collapsedProjects.sorted()) else { return nil }
    return String(decoding: data, as: UTF8.self)
  }

  static func storedValue(
    _ storedValue: String, settingCollapsed collapsed: Bool, for project: String
  ) -> String? {
    var projects = collapsedProjects(storedValue: storedValue)
    if collapsed {
      projects.insert(project)
    } else {
      projects.remove(project)
    }
    return Self.storedValue(for: projects)
  }
}

enum OverviewSidebarPreferences {
  static let defaultIsOpen = true
  static let defaultWidth: Double = 300
  static let widthRange: ClosedRange<Double> = 160...480
  /// `DrawerResizeHandle` の当たり判定の幅。サイドバーと端末の間に1本置く。
  static let handleWidth = Double(ViewerDrawerMetrics.resizeHandleWidth)

  static func isOpenKey(for id: ProjectWindowID) -> String {
    key("overview.sidebar.isOpen", for: id)
  }

  static func widthKey(for id: ProjectWindowID) -> String {
    key("overview.sidebar.width", for: id)
  }

  private static func key(_ base: String, for id: ProjectWindowID) -> String {
    // 読み込み中の pending に別のキーを使うと、閉じてあるサイドバーが起動のたびに一瞬開く。
    id == .initial || id == .pending ? base : "\(base).\(id.rawValue)"
  }

  /// 非有限値は既定の幅へ戻す。`clamp` だけでは NaN が通る。
  static func clamped(_ width: Double) -> Double {
    guard width.isFinite else { return defaultWidth }
    return min(max(width, widthRange.lowerBound), widthRange.upperBound)
  }

  /// サイドバーの領域で端末の最小幅が削られないよう、つまみも含める。
  static func occupiedWidth(isVisible: Bool, width: Double) -> CGFloat {
    isVisible ? CGFloat(clamped(width) + handleWidth) : 0
  }
}
