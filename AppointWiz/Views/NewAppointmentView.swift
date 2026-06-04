//
//  NewAppointmentView.swift
//  AppointWiz
//

import SwiftUI
import SwiftData

struct NewAppointmentView: View {
    @Environment(\.appPalette) private var palette
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @Query(sort: \Client.firstName) private var clients: [Client]
    @Query(sort: \Service.name) private var services: [Service]
    @Query private var businesses: [BusinessProfile]

    @State private var selectedClient: Client?
    @State private var selectedService: Service?
    @State private var durationMinutes = 60
    @State private var dateStr = ""
    @State private var timeStr = ""
    @State private var notes = ""

    private static let durationOptions = [30, 60, 90, 120, 150, 180]

    private var currencySymbol: String {
        CurrencySymbols.symbol(for: businesses.first?.currency ?? "HKD")
    }

    private var calculatedPrice: Double? {
        guard let client = selectedClient, let service = selectedService else { return nil }
        return AppDataService.appointmentPrice(client: client, service: service, durationMinutes: durationMinutes)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Client *") {
                    Picker("Client", selection: $selectedClient) {
                        Text("Select…").tag(Optional<Client>.none)
                        ForEach(clients) { client in
                            let rateLabel = client.hourlyRate.map { " · \(currencySymbol)\(Int($0))/hr" } ?? ""
                            Text("\(client.displayName)\(rateLabel)").tag(Optional(client))
                        }
                    }
                }
                Section("Service *") {
                    Picker("Service", selection: $selectedService) {
                        Text("Select…").tag(Optional<Service>.none)
                        ForEach(services.filter(\.isActive)) { service in
                            Text(service.name).tag(Optional(service))
                        }
                    }
                }
                Section("Duration *") {
                    Picker("Duration", selection: $durationMinutes) {
                        ForEach(Self.durationOptions, id: \.self) { mins in
                            Text(formatDuration(mins)).tag(mins)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                if let price = calculatedPrice {
                    Section {
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Session charge")
                                    .foregroundStyle(palette.primary)
                                if let hourly = selectedClient?.hourlyRate {
                                    Text("\(currencySymbol)\(Int(hourly))/hr × \(formatDuration(durationMinutes))")
                                        .font(.caption)
                                        .foregroundStyle(palette.mutedForeground)
                                }
                            }
                            Spacer()
                            Text(AppFormatters.currency(price, symbol: currencySymbol))
                                .font(.title3.bold())
                                .foregroundStyle(palette.primary)
                        }
                    }
                }
                Section("Date & Time *") {
                    TextField("YYYY-MM-DD", text: $dateStr)
                        #if os(iOS)
                        .keyboardType(.numbersAndPunctuation)
                        #endif
                    TextField("HH:MM (24h)", text: $timeStr)
                        #if os(iOS)
                        .keyboardType(.numbersAndPunctuation)
                        #endif
                }
                Section("Notes") {
                    TextField("Any notes…", text: $notes, axis: .vertical)
                }
            }
            .navigationTitle("New Appointment")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Book") { book() }
                }
            }
        }
    }

    private func formatDuration(_ mins: Int) -> String {
        if mins < 60 { return "\(mins) min" }
        if mins % 60 == 0 { return "\(mins / 60) hr" }
        return "\(mins / 60)h \(mins % 60)m"
    }

    private func book() {
        guard let client = selectedClient, let service = selectedService else { return }
        guard !dateStr.isEmpty, !timeStr.isEmpty else { return }
        guard let start = parseLocalDateTime(date: dateStr, time: timeStr) else { return }

        _ = AppDataService.createAppointment(
            in: modelContext,
            client: client,
            service: service,
            startTime: start,
            durationMinutes: durationMinutes,
            notes: notes.isEmpty ? nil : notes
        )
        dismiss()
    }

    private func parseLocalDateTime(date: String, time: String) -> Date? {
        let parts = date.split(separator: "-").compactMap { Int($0) }
        let timeParts = time.split(separator: ":").compactMap { Int($0) }
        guard parts.count == 3, timeParts.count >= 2 else { return nil }
        var components = DateComponents()
        components.year = parts[0]
        components.month = parts[1]
        components.day = parts[2]
        components.hour = timeParts[0]
        components.minute = timeParts[1]
        return Calendar.current.date(from: components)
    }
}
