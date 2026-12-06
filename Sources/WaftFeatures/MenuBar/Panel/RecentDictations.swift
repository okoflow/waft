import SwiftUI
import WaftCore

struct RecentDictations: View {
    private static let count = 3

    let history: HistoryModel
    let copied: CopyFeedback<Date>
    let canCopyLatest: Bool
    let copyLatest: () -> Void
    let showHistory: () -> Void

    var body: some View {
        let entries = Array(history.recentEntries.prefix(Self.count))

        VStack(alignment: .leading, spacing: Metrics.inlineSpacing) {
            HStack {
                Text("Recent")
                    .font(.panelHeading)
                    .foregroundStyle(Palette.secondaryText)
                    .textCase(.uppercase)
                    .accessibilityAddTraits(.isHeader)

                Spacer(minLength: 0)

                Button("Show History", action: showHistory)
                    .buttonStyle(.plain)
                    .font(.rowDetail)
                    .foregroundStyle(Palette.accentText)
            }

            if entries.isEmpty, canCopyLatest {
                Button("Copy Last Dictation", action: copyLatest)
                    .buttonStyle(PushButtonStyle())
            } else if entries.isEmpty {
                Text("No dictations yet")
                    .detailText()
            } else {
                SettingsCard(fill: Palette.panelCard) {
                    DividedForEach(entries, id: \.date) { entry in
                        RecentRow(
                            entry: entry,
                            isNewest: entry.date == entries.first?.date,
                            isCopied: copied.isShowing(entry.date),
                        ) {
                            history.copy(entry)
                            copied.show(entry.date)
                        }
                    }
                }
            }
        }
    }
}

private struct RecentRow: View {
    let entry: DictationHistory.Entry
    let isNewest: Bool
    let isCopied: Bool
    let copy: () -> Void

    private var trailing: Text {
        if isCopied {
            return Text("Copied")
        }

        guard isNewest else {
            return Text(entry.date, format: .relative(presentation: .numeric, unitsStyle: .abbreviated))
        }

        return Text("Copy")
    }

    var body: some View {
        Button(action: copy) {
            HStack(spacing: Metrics.controlSpacing) {
                Text(entry.preview)
                    .lineLimit(1)
                    .foregroundStyle(.primary)

                Spacer(minLength: 0)

                trailing
                    .foregroundStyle([isNewest, isCopied].contains(true) ? Palette.accentText : Palette.secondaryText)
            }
            .font(.rowDetail)
            .padding(.horizontal, Metrics.rowPadding)
            .frame(minHeight: Metrics.controlHeight + Metrics.inlineSpacing)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .help(Text("Copy"))
    }
}
