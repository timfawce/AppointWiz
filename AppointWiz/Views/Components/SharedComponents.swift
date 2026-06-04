//
//  SharedComponents.swift
//  AppointWiz
//

import SwiftUI

struct FilterChip: View {
    @Environment(\.appPalette) private var palette
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(isSelected ? .semibold : .medium))
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(isSelected ? palette.primary : palette.muted)
                .foregroundStyle(isSelected ? .white : palette.mutedForeground)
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
