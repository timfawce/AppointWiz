//
//  Formatters.swift
//  AppointWiz
//

import Foundation

enum CurrencySymbols {
    static let map: [String: String] = [
        "HKD": "HK$", "USD": "$", "EUR": "€", "GBP": "£",
        "SGD": "S$", "AUD": "A$", "CNY": "¥", "JPY": "¥",
    ]

    static func symbol(for currency: String) -> String {
        map[currency] ?? "HK$"
    }
}

enum AppFormatters {
    static func currency(_ amount: Double, symbol: String) -> String {
        "\(symbol)\(Int(amount.rounded()))"
    }

    static func appointmentDateTime(_ date: Date) -> String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
        let day = calendar.startOfDay(for: date)

        let datePart: String
        if day == today {
            datePart = "Today"
        } else if day == tomorrow {
            datePart = "Tomorrow"
        } else {
            datePart = date.formatted(.dateTime.month(.abbreviated).day())
        }
        let timePart = date.formatted(date: .omitted, time: .shortened)
        return "\(datePart) · \(timePart)"
    }

    static func shortDate(_ date: Date) -> String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
        let day = calendar.startOfDay(for: date)
        if day == today { return "Today" }
        if day == tomorrow { return "Tomorrow" }
        return date.formatted(.dateTime.month(.abbreviated).day())
    }

    static func timeAgo(_ date: Date) -> String {
        let diff = Date.now.timeIntervalSince(date)
        let mins = Int(diff / 60)
        if mins < 60 { return "\(mins)m ago" }
        let hrs = mins / 60
        if hrs < 24 { return "\(hrs)h ago" }
        return "\(hrs / 24)d ago"
    }

    static func durationMinutes(from start: Date, to end: Date) -> Int {
        Int(end.timeIntervalSince(start) / 60)
    }
}

enum StatusColors {
    static let appointment: [AppointmentStatus: String] = [
        .pending: "#F59E0B",
        .confirmed: "#3B82F6",
        .completed: "#10B981",
        .cancelled: "#EF4444",
        .noShow: "#9CA3AF",
    ]

    static let payment: [PaymentStatus: String] = [
        .unpaid: "#F97316",
        .paid: "#10B981",
        .refunded: "#8B5CF6",
    ]
}
