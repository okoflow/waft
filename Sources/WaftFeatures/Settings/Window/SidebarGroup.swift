import SwiftUI

struct SidebarGroup {
    static let top = [
        SidebarGroup(title: "Voice", panes: [.dictation, .languages, .speechModel, .dictionary]),
        SidebarGroup(title: "Text", panes: [.modes, .apps, .aiModel, .translation]),
    ]

    static let bottom = SidebarGroup(title: "App", panes: [.history, .general, .pro])

    static let panes = (top + [bottom]).flatMap(\.panes)

    let title: LocalizedStringKey?
    let panes: [SettingsPane]
}
