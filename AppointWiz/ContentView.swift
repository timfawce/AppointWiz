//
//  ContentView.swift
//  AppointWiz
//
//  Kept for compatibility with the default Xcode template name.
//  The app entry point is RootView (see AppointWizApp.swift).
//

import SwiftUI
import SwiftData

struct ContentView: View {
    var body: some View {
        RootView()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [
            BusinessProfile.self,
            Client.self,
            Service.self,
            Appointment.self,
            Expense.self,
        ], inMemory: true)
}
