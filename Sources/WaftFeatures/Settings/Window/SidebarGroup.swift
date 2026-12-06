import SwiftUI

struct SidebarGroup {
    static let top = [
        SidebarGroup(title: nil, panes: [.guide]),
        SidebarGroup(title: "Voice", panes: [.dictation, .speech, .dictionary]),
        SidebarGroup(title: "Text", panes: [.modes, .aiModel, .translation]),
    ]

    static let bottom = SidebarGroup(title: "App", panes: [.history, .general, .pro])

    static let panes = (top + [bottom]).flatMap(\.panes)

    static let guided = top.filter { $0.title != nil } + [bottom]

    let title: LocalizedStringKey?
    let panes: [SettingsPane]
}
