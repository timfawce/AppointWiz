//
//  AppTheme.swift
//  AppointWiz
//

import SwiftUI

struct AppPalette {
    let background: Color
    let foreground: Color
    let card: Color
    let primary: Color
    let muted: Color
    let mutedForeground: Color
    let border: Color
    let destructive: Color

    static let light = AppPalette(
        background: Color(red: 1.0, green: 0.98, blue: 0.94),
        foreground: Color(red: 0.11, green: 0.09, blue: 0.07),
        card: .white,
        primary: Color(red: 0.94, green: 0.47, blue: 0.13),
        muted: Color(red: 0.96, green: 0.94, blue: 0.90),
        mutedForeground: Color(red: 0.47, green: 0.41, blue: 0.35),
        border: Color(red: 0.90, green: 0.86, blue: 0.80),
        destructive: Color(red: 0.94, green: 0.27, blue: 0.27)
    )

    static let dark = AppPalette(
        background: Color(red: 0.10, green: 0.09, blue: 0.08),
        foreground: Color(red: 0.96, green: 0.94, blue: 0.91),
        card: Color(red: 0.16, green: 0.14, blue: 0.12),
        primary: Color(red: 0.96, green: 0.52, blue: 0.20),
        muted: Color(red: 0.20, green: 0.18, blue: 0.16),
        mutedForeground: Color(red: 0.65, green: 0.58, blue: 0.50),
        border: Color(red: 0.28, green: 0.24, blue: 0.20),
        destructive: Color(red: 0.94, green: 0.27, blue: 0.27)
    )
}

private struct AppPaletteKey: EnvironmentKey {
    static let defaultValue = AppPalette.light
}

extension EnvironmentValues {
    var appPalette: AppPalette {
        get { self[AppPaletteKey.self] }
        set { self[AppPaletteKey.self] = newValue }
    }
}

@MainActor
@Observable
final class ThemeManager {
    var preference: ThemePreference {
        didSet { UserDefaults.standard.set(preference.rawValue, forKey: "themePreference") }
    }

    init() {
        let raw = UserDefaults.standard.string(forKey: "themePreference") ?? ThemePreference.system.rawValue
        preference = ThemePreference(rawValue: raw) ?? .system
    }

    func resolvedPalette(colorScheme: ColorScheme) -> AppPalette {
        switch preference {
        case .light: return .light
        case .dark: return .dark
        case .system: return colorScheme == .dark ? .dark : .light
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r, g, b: Double
        switch hex.count {
        case 6:
            r = Double((int >> 16) & 0xFF) / 255
            g = Double((int >> 8) & 0xFF) / 255
            b = Double(int & 0xFF) / 255
        default:
            r = 0.5; g = 0.5; b = 0.5
        }
        self.init(red: r, green: g, blue: b)
    }
}
