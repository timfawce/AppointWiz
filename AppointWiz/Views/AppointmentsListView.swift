//
//  AppointmentsListView.swift
//  AppointWiz
//

import SwiftUI
import SwiftData

struct AppointmentsListView: View {
    @Environment(\.appPalette) private var palette
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Appointment.startTime, order: .reverse) private var appointments: [Appointment]
    @Query private var businesses: [BusinessProfile]

    @State private var statusFilter: StatusFilter = .all
    @State private var paymentFilter: PaymentFilter = .all
    @State private var showNewAppointment = false

    private var currencySymbol: String {
        CurrencySymbols.symbol(for: businesses.first?.currency ?? "HKD")
    }

    enum StatusFilter: String, CaseIterable {
        case all, pending, confirmed, completed, cancelled
        var label: String {
            switch self {
            case .all: return "All"
            case .pending: return "Pending"
            case .confirmed: return "Confirmed"
            case .completed: return "Done"
            case .cancelled: return "Cancelled"
            }
        }
        var status: AppointmentStatus? {
            switch self {
            case .all: return nil
            case .pending: return .pending
            case .confirmed: return .confirmed
            case .completed: return .completed
            case .cancelled: return .cancelled
            }
        }
    }

    enum PaymentFilter: String, CaseIterable {
        case all, unpaid, paid
        var label: String {
            switch self {
            case .all: return "All"
            case .unpaid: return "Unpaid"
            case .paid: return "Paid"
            }
        }
    }

    private var filtered: [Appointment] {
        appointments.filter { apt in
            if let status = statusFilter.status, apt.status != status { return false }
            if paymentFilter != .all, apt.paymentStatus.rawValue != paymentFilter.rawValue { return false }
            return true
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                header
                filters
                List {
                    if filtered.isEmpty {
                        ContentUnavailableView("No appointments found", systemImage: "calendar")
                    } else {
                        ForEach(filtered) { apt in
                            NavigationLink(value: apt) {
                                appointmentCard(apt)
                            }
                            .listRowInsets(EdgeInsets(top: 5, leading: 16, bottom: 5, trailing: 16))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .contextMenu {
                                Button("Cancel appointment", role: .destructive) {
                                    apt.status = .cancelled
                                    try? modelContext.save()
                                }
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
            .background(palette.background)
            .navigationDestination(for: Appointment.self) { apt in
                AppointmentDetailView(appointment: apt)
            }
            .sheet(isPresented: $showNewAppointment) {
                NewAppointmentView()
            }
        }
    }

    private var header: some View {
        HStack {
            Text("Appointments")
                .font(.largeTitle.bold())
                .foregroundStyle(palette.foreground)
            Spacer()
            Button {
                showNewAppointment = true
            } label: {
                Image(systemName: "plus")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(palette.primary)
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    private var filters: some View {
        VStack(alignment: .leading, spacing: 12) {
            FilterChipGroup(
                label: "Status",
                options: StatusFilter.allCases.map { ($0, $0.label) },
                selection: $statusFilter
            )
            FilterChipGroup(
                label: "Payment",
                options: PaymentFilter.allCases.map { ($0, $0.label) },
                selection: $paymentFilter,
                chipStyle: paymentChipStyle
            )
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }

    private func paymentChipStyle(filter: PaymentFilter, isSelected: Bool) -> FilterChipStyle {
        if !isSelected {
            return .standard(isSelected: false, palette: palette)
        }
        switch filter {
        case .all:
            return .standard(isSelected: true, palette: palette)
        case .unpaid:
            return FilterChipStyle(
                background: Color(hex: StatusColors.payment[.unpaid] ?? "#EF4444").opacity(0.15),
                foreground: Color(hex: StatusColors.payment[.unpaid] ?? "#EF4444"),
                border: Color(hex: StatusColors.payment[.unpaid] ?? "#EF4444")
            )
        case .paid:
            return FilterChipStyle(
                background: Color(hex: StatusColors.payment[.paid] ?? "#22C55E").opacity(0.15),
                foreground: Color(hex: StatusColors.payment[.paid] ?? "#22C55E"),
                border: Color(hex: StatusColors.payment[.paid] ?? "#22C55E")
            )
        }
    }

    private func appointmentCard(_ apt: Appointment) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(apt.client?.displayName ?? "Unknown Client")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(palette.foreground)
                    HStack(spacing: 6) {
                        if let color = apt.service?.color {
                            Circle().fill(Color(hex: color)).frame(width: 8, height: 8)
                        }
                        Text(apt.service?.name ?? "Service")
                            .font(.caption)
                            .foregroundStyle(palette.mutedForeground)
                    }
                }
                Spacer()
                StatusBadge(
                    text: apt.status.label,
                    color: Color(hex: StatusColors.appointment[apt.status] ?? "#9CA3AF")
                )
            }
            HStack {
                Label(AppFormatters.appointmentDateTime(apt.startTime), systemImage: "clock")
                    .font(.caption)
                    .foregroundStyle(palette.mutedForeground)
                Spacer()
                StatusBadge(
                    text: apt.paymentStatus.rawValue,
                    color: Color(hex: StatusColors.payment[apt.paymentStatus] ?? "#9CA3AF"),
                    filled: false
                )
                Text(AppFormatters.currency(apt.price, symbol: currencySymbol))
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(palette.primary)
            }
        }
        .appCard()
    }
}
