import SwiftUI

struct GuideSettingsPane: View {
    let state: SettingsWindowState

    var body: some View {
        ForEach(SidebarGroup.guided, id: \.panes) { group in
            SettingsSection(group.title) {
                DividedForEach(group.panes, id: \.self) { pane in
                    GuideRow(pane: pane) {
                        state.selection = pane
                    }
                }
            }
        }
    }
}

private struct GuideRow: View {
    let pane: SettingsPane
    let open: () -> Void

    var body: some View {
        Button(action: open) {
            HStack(spacing: Metrics.iconLabelSpacing) {
                if pane == .pro {
                    WaftPlusMark(size: Metrics.guideTileSize)
                } else {
                    IconTile(symbolName: pane.symbolName, tint: pane.tint, size: Metrics.guideTileSize)
                }

                VStack(alignment: .leading, spacing: Metrics.labelSpacing) {
                    HStack(spacing: Metrics.inlineSpacing) {
                        Text(verbatim: pane.title)
                            .font(.rowTitle)

                        if pane.needsWaftPlus {
                            ProBadge()
                        }
                    }

                    Text(verbatim: pane.summary)
                        .detailText()
                }

                Spacer(minLength: 0)

                Image(systemName: "chevron.forward")
                    .font(.glyph)
                    .foregroundStyle(Palette.secondaryText)
                    .frame(width: Metrics.controlHeight, height: Metrics.controlHeight)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: pane.title))
        .accessibilityHint(Text(verbatim: pane.summary))
        .settingsRowPadding()
    }
}
