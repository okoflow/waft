import SwiftUI

struct ChoiceFlow: Layout {
    let spacing: CGFloat

    static func lines(of widths: [CGFloat], fitting width: CGFloat, spacing: CGFloat) -> [Range<Int>] {
        let greedy = greedyLines(of: widths, fitting: width, spacing: spacing)
        guard greedy.count > 1 else { return greedy }

        let size = (widths.count + greedy.count - 1) / greedy.count
        let balanced = stride(from: 0, to: widths.count, by: size).map { $0 ..< min($0 + size, widths.count) }
        let fits = balanced.allSatisfy { line in
            widths[line].reduce(0, +) + spacing * CGFloat(line.count - 1) <= width
        }

        guard fits, balanced.count == greedy.count else { return greedy }

        return balanced
    }

    private static func greedyLines(of widths: [CGFloat], fitting width: CGFloat, spacing: CGFloat) -> [Range<Int>] {
        var lines: [Range<Int>] = []
        var start = 0
        var used: CGFloat = 0

        for (index, itemWidth) in widths.enumerated() {
            let needed = index == start ? itemWidth : used + spacing + itemWidth

            if index > start, needed > width {
                lines.append(start ..< index)
                start = index
                used = itemWidth

                continue
            }

            used = needed
        }

        guard start < widths.count else { return lines }

        return lines + [start ..< widths.count]
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let height = sizes.reduce(0) { max($0, $1.height) }
        let natural = sizes.reduce(0) { $0 + $1.width } + spacing * CGFloat(max(sizes.count - 1, 0))
        guard let width = proposal.width else { return CGSize(width: natural, height: height) }

        let count = CGFloat(Self.lines(of: sizes.map(\.width), fitting: width, spacing: spacing).count)

        return CGSize(width: width, height: height * count + spacing * max(count - 1, 0))
    }

    func placeSubviews(in bounds: CGRect, proposal _: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let height = sizes.reduce(0) { max($0, $1.height) }
        var top = bounds.minY

        for line in Self.lines(of: sizes.map(\.width), fitting: bounds.width, spacing: spacing) {
            let natural = sizes[line].reduce(0) { $0 + $1.width } + spacing * CGFloat(line.count - 1)
            let extra = max(bounds.width - natural, 0) / CGFloat(line.count)
            var leading = bounds.minX

            for index in line {
                let width = sizes[index].width + extra

                subviews[index].place(
                    at: CGPoint(x: leading, y: top),
                    anchor: .topLeading,
                    proposal: ProposedViewSize(width: width, height: height),
                )

                leading += width + spacing
            }

            top += height + spacing
        }
    }
}
