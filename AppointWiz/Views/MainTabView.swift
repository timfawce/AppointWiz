//
//  MainTabView.swift
//  AppointWiz
//

import SwiftUI
import SwiftData

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        TabView {
            Tab("Dashboard", systemImage: "house") {
                DashboardView()
            }
            Tab("Appointments", systemImage: "calendar") {
                AppointmentsListView()
            }
            Tab("Clients", systemImage: "person.2") {
                ClientsListView()
            }
            Tab("Services", systemImage: "book") {
                ServicesListView()
            }
            Tab("Tax & MPF", systemImage: "chart.bar.doc.horizontal") {
                TaxView()
            }
            Tab("Settings", systemImage: "gearshape") {
                SettingsView()
            }
        }
        .onAppear {
            _ = AppDataService.ensureBusiness(in: modelContext)
            SeedDataService.seedIfEmpty(in: modelContext)
        }
    }
}
