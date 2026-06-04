//
//  AppointWizApp.swift
//  AppointWiz
//

import SwiftUI
import SwiftData

@main
struct AppointWizApp: App {
    let sharedModelContainer: ModelContainer

    init() {
        sharedModelContainer = Self.makeModelContainer()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(sharedModelContainer)
    }

    private static func makeModelContainer() -> ModelContainer {
        let schema = Schema([
            BusinessProfile.self,
            Client.self,
            Service.self,
            Appointment.self,
            Expense.self,
        ])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        if let container = try? ModelContainer(for: schema, configurations: [configuration]) {
            return container
        }

        // Client model changed without a migration plan — reset the on-device store once and retry.
        removePersistentStore(at: configuration.url)

        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }

    private static func removePersistentStore(at url: URL) {
        let fileManager = FileManager.default
        let related = [url.path, url.path + "-shm", url.path + "-wal"]
        for path in related where fileManager.fileExists(atPath: path) {
            try? fileManager.removeItem(atPath: path)
        }
        if fileManager.fileExists(atPath: url.path) {
            try? fileManager.removeItem(at: url)
        }
    }
}
