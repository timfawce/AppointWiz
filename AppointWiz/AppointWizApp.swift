//
//  AppointWizApp.swift
//  AppointWiz
//

import SwiftUI
import SwiftData

@main
struct AppointWizApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            BusinessProfile.self,
            Client.self,
            Service.self,
            Appointment.self,
            Expense.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(sharedModelContainer)
    }
}
