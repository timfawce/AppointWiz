//
//  AppointmentDetailView.swift
//  AppointWiz
//

import SwiftUI
import SwiftData

struct AppointmentDetailView: View {
    @Environment(\.appPalette) private var palette
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var businesses: [BusinessProfile]

    @Bindable var appointment: Appointment

    private var currencySymbol: String {
        CurrencySymbols.symbol(for: businesses.first?.currency ?? "HKD")
    }

    private var business: BusinessProfile? { businesses.first }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                heroCard
                detailsSection
                if appointment.client?.email != nil
                    || appointment.client?.primaryContactPhone != nil {
                    clientSection
                }
                if let notes = appointment.notes, !notes.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        SectionHeader(title: "Notes")
                        Text(notes)
                            .font(.subheadline)
                            .appCard()
                    }
                }
                paymentSection
                if let contact = appointment.client?.primaryContactPhone, !contact.isEmpty {
                    Button(action: sendWhatsAppPaymentRequest) {
                        Label("Send Payment Request via WhatsApp", systemImage: "message")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(hex: "#25D366"))
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                if appointment.status != .cancelled && appointment.status != .completed {
                    statusActions
                }
            }
            .padding(20)
        }
        .background(palette.background)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(appointment.client?.displayName ?? "Unknown Client")
                .font(.title2.bold())
            HStack(spacing: 8) {
                if let color = appointment.service?.color {
                    Circle().fill(Color(hex: color)).frame(width: 10, height: 10)
                }
                Text(appointment.service?.name ?? "Service")
                    .font(.subheadline.weight(.medium))
            }
            HStack(spacing: 10) {
                StatusBadge(
                    text: appointment.status.label,
                    color: Color(hex: StatusColors.appointment[appointment.status] ?? "#9CA3AF")
                )
                StatusBadge(
                    text: appointment.paymentStatus.rawValue,
                    color: Color(hex: StatusColors.payment[appointment.paymentStatus] ?? "#9CA3AF"),
                    filled: false
                )
                Spacer()
                Text(AppFormatters.currency(appointment.price, symbol: currencySymbol))
                    .font(.title3.bold())
                    .foregroundStyle(palette.primary)
            }
        }
        .appCard()
    }

    private var detailsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Details")
            detailRow(icon: "calendar", label: "Date", value: appointment.startTime.formatted(.dateTime.weekday(.wide).month(.wide).day()))
            detailRow(
                icon: "clock",
                label: "Time",
                value: "\(appointment.startTime.formatted(date: .omitted, time: .shortened)) – \(appointment.endTime.formatted(date: .omitted, time: .shortened))"
            )
            detailRow(
                icon: "timer",
                label: "Duration",
                value: "\(AppFormatters.durationMinutes(from: appointment.startTime, to: appointment.endTime)) min"
            )
        }
    }

    private var clientSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionHeader(title: "Client")
            if let email = appointment.client?.email {
                detailRow(icon: "envelope", label: "Email", value: email)
            }
            if let mobile = appointment.client?.mobile {
                detailRow(icon: "iphone", label: "Mobile", value: mobile)
            }
            if let home = appointment.client?.homePhone {
                detailRow(icon: "house", label: "Home", value: home)
            }
            if let work = appointment.client?.workPhone {
                detailRow(icon: "building.2", label: "Work", value: work)
            }
        }
    }

    private func detailRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(palette.mutedForeground)
                .frame(width: 20)
            Text(label)
                .font(.caption)
                .foregroundStyle(palette.mutedForeground)
                .frame(width: 72, alignment: .leading)
            Text(value)
                .font(.subheadline.weight(.medium))
            Spacer()
        }
        .padding(.vertical, 8)
    }

    private var paymentSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Payment")
            HStack(spacing: 10) {
                paymentButton(
                    title: appointment.paymentStatus == .paid ? "✓ Paid" : "Mark as Paid",
                    color: Color(hex: "#10B981"),
                    filled: appointment.paymentStatus == .paid
                ) {
                    appointment.paymentStatus = .paid
                    save()
                }
                paymentButton(
                    title: appointment.paymentStatus == .unpaid ? "✗ Unpaid" : "Mark Unpaid",
                    color: Color(hex: "#F97316"),
                    filled: appointment.paymentStatus == .unpaid
                ) {
                    appointment.paymentStatus = .unpaid
                    save()
                }
            }
        }
    }

    private func paymentButton(title: String, color: Color, filled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(filled ? color : .clear)
                .foregroundStyle(filled ? .white : color)
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(color, lineWidth: 1.5))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }

    private var statusActions: some View {
        let actions: [(AppointmentStatus, String)] = [
            (.confirmed, "Confirm"),
            (.completed, "Mark Done"),
            (.cancelled, "Cancel"),
            (.noShow, "No Show"),
        ].filter { $0.0 != appointment.status }

        return VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Update Status")
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(actions, id: \.0) { status, label in
                    Button {
                        appointment.status = status
                        save()
                    } label: {
                        Text(label)
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .foregroundStyle(Color(hex: StatusColors.appointment[status] ?? "#9CA3AF"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: StatusColors.appointment[status] ?? "#9CA3AF"), lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func save() {
        try? modelContext.save()
    }

    private func sendWhatsAppPaymentRequest() {
        guard let phone = appointment.client?.primaryContactPhone else { return }
        let digits = phone.filter(\.isNumber)
        guard !digits.isEmpty else { return }

        let date = appointment.startTime.formatted(.dateTime.month(.abbreviated).day().year())
        let time = appointment.startTime.formatted(date: .omitted, time: .shortened)
        var message = "Hi \(appointment.client?.firstName ?? "there")! 👋\n\nYour \(appointment.service?.name ?? "session") session on \(date) at \(time) is \(AppFormatters.currency(appointment.price, symbol: currencySymbol)).\n"

        let preferred = appointment.client?.preferredPaymentMethod
        if preferred == "payme" || (preferred == nil && business?.paymePhone != nil) {
            if let payme = business?.paymePhone {
                message += "\nPlease pay via PayMe to: \(payme)\nRef: Apt"
            } else {
                message += "\nPlease pay via PayMe."
            }
        } else if preferred == "cash" {
            message += "\nPlease pay cash at the session."
        } else if let label = PaymentMethods.label(for: preferred) {
            message += "\nPlease pay via \(label)."
        } else {
            message += "\nPlease arrange payment at your earliest convenience."
        }
        message += "\n\nThank you! 🙏"

        let encoded = message.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        if let url = URL(string: "https://wa.me/\(digits)?text=\(encoded)") {
            #if os(iOS)
            UIApplication.shared.open(url)
            #elseif os(macOS)
            NSWorkspace.shared.open(url)
            #endif
        }
    }
}

#if os(iOS)
import UIKit
#elseif os(macOS)
import AppKit
#endif
