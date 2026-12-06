import Foundation
import Observation
import WaftCore

@Observable
final class SettingsWindowState {
    var selection = SettingsPane.dictation {
        didSet { closeEditor() }
    }

    var editedMode: Mode?
    var editedTextTask: TextTask.Kind?

    let copiedEntries = CopyFeedback<Date>()

    private(set) var hoveredPane: SettingsPane?

    func closeEditor() {
        editedMode = nil
        editedTextTask = nil
    }

    func passesWaftPlusGate(isUnlocked: Bool) -> Bool {
        guard isUnlocked else {
            selection = .pro

            return false
        }

        return true
    }

    func move(by offset: Int) {
        let panes = SidebarGroup.panes
        guard let index = panes.firstIndex(of: selection) else { return }

        selection = panes[min(max(index + offset, 0), panes.count - 1)]
    }

    func hover(_ pane: SettingsPane, _ isHovering: Bool) {
        guard !isHovering else {
            hoveredPane = pane

            return
        }
        guard hoveredPane == pane else { return }

        hoveredPane = nil
    }
}
