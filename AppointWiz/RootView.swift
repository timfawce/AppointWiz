//
//  RootView.swift
//  AppointWiz
//

import SwiftUI
import SwiftData

struct RootView: View {
    @Environment(\.colorScheme) private var colorScheme
    @State private var themeManager = ThemeManager()
    @State private var showSplash = true

    var body: some View {
        Group {
            if showSplash {
                SplashView {
                    withAnimation { showSplash = false }
                }
            } else {
                MainTabView()
            }
        }
        .environment(\.appPalette, themeManager.resolvedPalette(colorScheme: colorScheme))
        .environment(themeManager)
        .preferredColorScheme(preferredScheme)
    }

    private var preferredScheme: ColorScheme? {
        switch themeManager.preference {
        case .light: return .light
        case .dark: return .dark
        case .system: return nil
        }
    }
}

#Preview {
    RootView()
        .modelContainer(for: [
            BusinessProfile.self,
            Client.self,
            Service.self,
            Appointment.self,
            Expense.self,
        ], inMemory: true)
}
