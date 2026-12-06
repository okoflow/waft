import Testing
import WaftCore
@testable import WaftFeatures

struct SettingsWindowStateTests {
    @Test
    func `opens on the guide`() {
        #expect(SettingsWindowState().selection == .guide)
    }

    @Test(arguments: [
        (SettingsPane.dictation, 1, SettingsPane.speech),
        (.guide, -1, .guide),
        (.pro, 1, .pro),
        (.dictation, 3, .modes),
    ])
    func `moves the selection by an offset within the panes`(selected: SettingsPane, offset: Int, moved: SettingsPane) {
        let state = SettingsWindowState()
        state.selection = selected
        state.move(by: offset)

        #expect(state.selection == moved)
    }

    @Test
    func `closes the editors when the selection changes`() {
        let state = SettingsWindowState()
        state.editedMode = .clean
        state.editedTextTask = .fix
        state.selection = .modes

        #expect(state.editedMode == nil)
        #expect(state.editedTextTask == nil)
    }

    @Test(arguments: [false, true])
    func `shows Waft+ only when the feature is locked`(isUnlocked: Bool) {
        let state = SettingsWindowState()
        state.selection = .modes

        #expect(state.passesWaftPlusGate(isUnlocked: isUnlocked) == isUnlocked)
        #expect(state.selection == (isUnlocked ? .modes : .pro))
    }

    @Test
    func `clears the hover only for the pane that is hovered`() {
        let state = SettingsWindowState()
        state.hover(.general, true)
        state.hover(.dictation, false)

        #expect(state.hoveredPane == .general)

        state.hover(.general, false)

        #expect(state.hoveredPane == nil)
    }
}
