//
//  SharedComponents.swift
//  AppointWiz
//

import SwiftUI

struct FilterChipStyle {
    var background: Color
    var foreground: Color
    var border: Color?

    static func standard(isSelected: Bool, palette: AppPalette) -> FilterChipStyle {
        FilterChipStyle(
            background: isSelected ? palette.primary : palette.muted,
            foreground: isSelected ? .white : palette.mutedForeground,
            border: nil
        )
    }
}

struct FilterChip: View {
    @Environment(\.appPalette) private var palette
    let title: String
    var isSelected: Bool = false
    var style: FilterChipStyle?
    let action: () -> Void

    init(title: String, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.isSelected = isSelected
        self.style = nil
        self.action = action
    }

    init(title: String, style: FilterChipStyle, action: @escaping () -> Void) {
        self.title = title
        self.isSelected = false
        self.style = style
        self.action = action
    }

    private var resolved: FilterChipStyle {
        style ?? .standard(isSelected: isSelected, palette: palette)
    }

    var body: some View {
        let chip = resolved
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight((style != nil || isSelected) ? .semibold : .medium))
                .lineLimit(1)
                .minimumScaleFactor(0.85)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(chip.background)
                .foregroundStyle(chip.foreground)
                .overlay {
                    if let border = chip.border {
                        Capsule().stroke(border, lineWidth: 1.5)
                    }
                }
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

struct StatusBadge: View {
    let text: String
    let color: Color
    var filled = true

    var body: some View {
        Text(text)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(filled ? color : color.opacity(0.12))
            .foregroundStyle(filled ? .white : color)
            .overlay {
                if !filled {
                    Capsule().stroke(color, lineWidth: 1)
                }
            }
            .clipShape(Capsule())
    }
}

struct CardStyle: ViewModifier {
    @Environment(\.appPalette) private var palette

    func body(content: Content) -> some View {
        content
            .padding(14)
            .background(palette.card)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(palette.border, lineWidth: 1)
            )
    }
}

extension View {
    func appCard() -> some View {
        modifier(CardStyle())
    }

    @ViewBuilder
    func appTextFieldStyle() -> some View {
        #if os(iOS)
        self.textFieldStyle(.roundedBorder)
        #else
        self
        #endif
    }
}

struct SectionHeader: View {
    @Environment(\.appPalette) private var palette
    let title: String

    var body: some View {
        Text(title.uppercased())
            .font(.caption.weight(.semibold))
            .foregroundStyle(palette.mutedForeground)
            .tracking(0.8)
    }
}

/// Lays out chips left-to-right and wraps to new lines instead of clipping off-screen.
struct FlowLayout: Layout {
    var horizontalSpacing: CGFloat = 8
    var verticalSpacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        let result = arrangeSubviews(subviews, maxWidth: width)
        return CGSize(width: width.isFinite ? width : result.size.width, height: result.size.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrangeSubviews(subviews, maxWidth: bounds.width)
        for (index, frame) in result.frames.enumerated() where index < subviews.count {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                proposal: ProposedViewSize(frame.size)
            )
        }
    }

    private func arrangeSubviews(_ subviews: Subviews, maxWidth: CGFloat) -> (frames: [CGRect], size: CGSize) {
        var frames: [CGRect] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxLineWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > maxWidth {
                maxLineWidth = max(maxLineWidth, x - horizontalSpacing)
                x = 0
                y += rowHeight + verticalSpacing
                rowHeight = 0
            }
            frames.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            rowHeight = max(rowHeight, size.height)
            x += size.width + horizontalSpacing
        }

        maxLineWidth = max(maxLineWidth, x > 0 ? x - horizontalSpacing : 0)
        let totalHeight = y + rowHeight
        return (frames, CGSize(width: maxLineWidth, height: totalHeight))
    }
}

struct FilterChipGroup<Selection: Hashable>: View {
    @Environment(\.appPalette) private var palette
    let label: String
    let options: [(Selection, String)]
    @Binding var selection: Selection
    var chipStyle: ((Selection, Bool) -> FilterChipStyle)?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.caption.weight(.semibold))
                .foregroundStyle(palette.mutedForeground)
            FlowLayout(horizontalSpacing: 8, verticalSpacing: 8) {
                ForEach(options, id: \.0) { option, title in
                    let isSelected = selection == option
                    let style = chipStyle?(option, isSelected)
                        ?? .standard(isSelected: isSelected, palette: palette)
                    FilterChip(title: title, style: style) {
                        selection = option
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

