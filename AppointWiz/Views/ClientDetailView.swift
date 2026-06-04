//
//  ClientDetailView.swift
//  AppointWiz
//

import SwiftUI
import SwiftData

struct ClientDetailView: View {
    @Environment(\.appPalette) private var palette
    @Environment(\.modelContext) private var modelContext
    @Query private var businesses: [BusinessProfile]

    @Bindable var client: Client

    @State private var showRateEdit = false
    @State private var rateInput = ""

    private var currencySymbol: String {
        CurrencySymbols.symbol(for: businesses.first?.currency ?? "HKD")
    }

    private var summary: ClientSummary {
        AppDataService.clientSummary(client)
    }

    private var appointments: [Appointment] {
        (client.appointments ?? []).sorted { $0.startTime > $1.startTime }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                header
                statsRow
                paymentSection
                if let notes = client.notes, !notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Notes")
                        Text(notes).font(.subheadline).appCard()
                    }
                }
                appointmentHistory
            }
            .padding(20)
        }
        .background(palette.background)
        .navigationTitle(client.name)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .sheet(isPresented: $showRateEdit) {
            NavigationStack {
                Form {
                    TextField("Rate (\(currencySymbol)/hr)", text: $rateInput)
                        #if os(iOS)
                        .keyboardType(.decimalPad)
                        #endif
                }
                .navigationTitle("Hourly Rate")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showRateEdit = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            if rateInput.isEmpty {
                                client.hourlyRate = nil
                            } else if let value = Double(rateInput) {
                                client.hourlyRate = value
                            }
                            try? modelContext.save()
                            showRateEdit = false
                        }
                    }
                }
            }
            .presentationDetents([.medium])
        }
        .navigationDestination(for: Appointment.self) { apt in
            AppointmentDetailView(appointment: apt)
        }
    }

    private var header: some View {
        let initials = client.name.split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
            .map { String($0) }
            .joined()
            .uppercased()

        return VStack(spacing: 8) {
            Text(initials)
                .font(.title.bold())
                .foregroundStyle(palette.primary)
                .frame(width: 72, height: 72)
                .background(palette.primary.opacity(0.15))
                .clipShape(Circle())
            Text(client.name)
                .font(.title2.bold())
            if let email = client.email, !email.isEmpty {
                Text(email)
                    .font(.subheadline)
                    .foregroundStyle(palette.mutedForeground)
            }
            if let phone = client.phone {
                Text(phone)
                    .font(.subheadline)
                    .foregroundStyle(palette.mutedForeground)
            }
            if let pay = PaymentMethods.label(for: client.preferredPaymentMethod) {
                Text("Pays via \(pay)")
                    .font(.caption)
                    .foregroundStyle(palette.primary)
            }
            Text("Client since \(client.createdAt.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption)
                .foregroundStyle(palette.mutedForeground)
        }
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            statBox(title: "Total Spent", value: AppFormatters.currency(summary.totalSpent, symbol: currencySymbol))
            statBox(title: "Visits", value: "\(summary.totalAppointments)")
            Button {
                rateInput = client.hourlyRate.map { String($0) } ?? ""
                showRateEdit = true
            } label: {
                VStack(spacing: 4) {
                    Text(client.hourlyRate.map { AppFormatters.currency($0, symbol: currencySymbol) } ?? "—")
                        .font(.headline.bold())
                        .foregroundStyle(palette.primary)
                    Text("Hourly Rate")
                        .font(.caption2)
                        .foregroundStyle(palette.primary)
                    Text("tap to edit")
                        .font(.caption2)
                        .foregroundStyle(palette.primary.opacity(0.8))
                }
                .frame(maxWidth: .infinity)
                .padding(14)
                .background(palette.primary.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(palette.primary.opacity(0.3)))
            }
            .buttonStyle(.plain)
        }
    }

    private func statBox(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline.bold())
            Text(title)
                .font(.caption2)
                .foregroundStyle(palette.mutedForeground)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .appCard()
    }

    private var paymentSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Preferred payment")
            Menu {
                Button("None") { client.preferredPaymentMethod = nil; save() }
                ForEach(PaymentMethods.options) { method in
                    Button(method.label) {
                        client.preferredPaymentMethod = method.id
                        save()
                    }
                }
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(PaymentMethods.label(for: client.preferredPaymentMethod) ?? "Not set — tap to choose")
                            .font(.subheadline.weight(.semibold))
                        if let desc = PaymentMethods.description(for: client.preferredPaymentMethod) {
                            Text(desc)
                                .font(.caption)
                                .foregroundStyle(palette.mutedForeground)
                        }
                    }
                    Spacer()
                    Image(systemName: "chevron.down")
                        .foregroundStyle(palette.mutedForeground)
                }
                .appCard()
            }
        }
    }

    private var appointmentHistory: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Appointment History")
                .font(.subheadline.weight(.semibold))
            if appointments.isEmpty {
                Text("No appointments yet")
                    .font(.caption)
                    .foregroundStyle(palette.mutedForeground)
            } else {
                ForEach(appointments) { apt in
                    NavigationLink(value: apt) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(apt.service?.name ?? "Service")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(palette.foreground)
                                Text("\(apt.startTime.formatted(date: .abbreviated, time: .omitted)) · \(apt.startTime.formatted(date: .omitted, time: .shortened))")
                                    .font(.caption)
                                    .foregroundStyle(palette.mutedForeground)
                            }
                            Spacer()
                            StatusBadge(
                                text: apt.status.label,
                                color: Color(hex: StatusColors.appointment[apt.status] ?? "#9CA3AF")
                            )
                            Text(AppFormatters.currency(apt.price, symbol: currencySymbol))
                                .font(.caption.weight(.bold))
                                .foregroundStyle(palette.primary)
                        }
                        .appCard()
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func save() {
        try? modelContext.save()
    }
}
