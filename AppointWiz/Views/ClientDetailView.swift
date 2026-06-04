//
//  ClientDetailView.swift
//  AppointWiz
//

import SwiftUI
import SwiftData

struct ClientDetailView: View {
    @Environment(\.appPalette) private var palette
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var businesses: [BusinessProfile]

    @Bindable var client: Client

    @State private var showEditor = false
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
            VStack(alignment: .leading, spacing: 20) {
                header
                contactSection
                addressSection
                preferredLocationSection
                emergencySection
                statsRow
                paymentSection
                notesSection
                appointmentHistory
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
        }
        .background(palette.background)
        .navigationTitle(client.displayName)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { showEditor = true }
            }
        }
        .sheet(isPresented: $showEditor) {
            ClientEditorSheet(mode: .edit(client)) {
                dismiss()
            }
        }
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
        VStack(spacing: 8) {
            ClientAvatarView(client: client, size: 72, backgroundColor: palette.primary)

            if let cn = client.chineseName, !cn.isEmpty {
                Text(cn)
                    .font(.title2.bold())
            }

            let en = client.englishName
            if !en.isEmpty {
                Text(en)
                    .font(client.chineseName?.isEmpty == false ? .subheadline.weight(.semibold) : .title2.bold())
                    .foregroundStyle(client.chineseName?.isEmpty == false ? palette.mutedForeground : palette.foreground)
            }

            Text("Client since \(client.createdAt.formatted(date: .abbreviated, time: .omitted))")
                .font(.caption)
                .foregroundStyle(palette.mutedForeground)
        }
        .frame(maxWidth: .infinity)
    }

    private var contactSection: some View {
        detailSection(title: "Contact") {
            if let email = client.email, !email.isEmpty {
                contactRow(icon: "envelope", label: "Email", value: email)
            }
            if let mobile = client.mobile, !mobile.isEmpty {
                contactRow(icon: "iphone", label: "Mobile", value: mobile)
            }
            if let home = client.homePhone, !home.isEmpty {
                contactRow(icon: "house", label: "Home Phone", value: home)
            }
            if let work = client.workPhone, !work.isEmpty {
                contactRow(icon: "building.2", label: "Work Phone", value: work)
            }
            if client.email == nil && client.primaryContactPhone == nil {
                placeholderText("No contact details — tap Edit to add")
            }
        }
    }

    private var addressSection: some View {
        detailSection(title: "Address") {
            addressLinesBlock(client.homeAddressLines, emptyMessage: "Not set — tap Edit to add")
        }
    }

    private var preferredLocationSection: some View {
        detailSection(title: "Preferred location") {
            if client.preferredLocationSameAsHome {
                if client.homeAddressLines.isEmpty {
                    placeholderText("Same as above — add a home address in Edit")
                } else {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Same as above")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(palette.mutedForeground)
                        addressLinesBlock(client.homeAddressLines, emptyMessage: "")
                    }
                }
            } else {
                addressLinesBlock(client.preferredLocationLines, emptyMessage: "Not set — tap Edit to add")
            }
        }
    }

    @ViewBuilder
    private var emergencySection: some View {
        if client.emergencyContactName != nil || client.emergencyPhone != nil {
            detailSection(title: "Emergency contact") {
                if let name = client.emergencyContactName {
                    Text(name)
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                if let phone = client.emergencyPhone, !phone.isEmpty {
                    Label(phone, systemImage: "phone")
                        .font(.subheadline)
                        .foregroundStyle(palette.mutedForeground)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
    }

    private var paymentSection: some View {
        detailSection(title: "Preferred payment") {
            Text(PaymentMethods.label(for: client.preferredPaymentMethod) ?? "Not set")
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
            if let desc = PaymentMethods.description(for: client.preferredPaymentMethod) {
                Text(desc)
                    .font(.caption)
                    .foregroundStyle(palette.mutedForeground)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                placeholderText("Tap Edit to set payment method")
            }
        }
    }

    private var notesSection: some View {
        detailSection(title: "Notes") {
            if let notes = client.notes, !notes.isEmpty {
                Text(notes)
                    .font(.subheadline)
                    .foregroundStyle(palette.foreground)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                placeholderText("No notes — tap Edit to add")
            }
        }
    }

    private func detailSection<Content: View>(
        title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: title)
            VStack(alignment: .leading, spacing: 10) {
                content()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .appCard()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func addressLinesBlock(_ lines: [String], emptyMessage: String) -> some View {
        if lines.isEmpty, !emptyMessage.isEmpty {
            placeholderText(emptyMessage)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                    Text(line)
                        .font(.subheadline)
                        .foregroundStyle(palette.foreground)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .multilineTextAlignment(.leading)
                }
            }
        }
    }

    private func placeholderText(_ text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(palette.mutedForeground)
            .frame(maxWidth: .infinity, alignment: .leading)
            .multilineTextAlignment(.leading)
    }

    private func contactRow(icon: String, label: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(palette.primary)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption2)
                    .foregroundStyle(palette.mutedForeground)
                Text(value)
                    .font(.subheadline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .multilineTextAlignment(.leading)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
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
        .frame(maxWidth: .infinity)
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
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
