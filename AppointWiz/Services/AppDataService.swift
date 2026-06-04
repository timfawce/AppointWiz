//
//  AppDataService.swift
//  AppointWiz
//

import Foundation
import SwiftData

struct ClientSummary {
    let totalAppointments: Int
    let totalSpent: Double
    let lastVisit: Date?
}

struct DashboardStats {
    let todayAppointments: Int
    let thisWeekAppointments: Int
    let totalClients: Int
    let totalRevenue: Double
    let pendingCount: Int
    let confirmedCount: Int
    let completedCount: Int
    let cancelledCount: Int
    let revenueToday: Double
    let revenueThisWeek: Double
    let revenueThisMonth: Double
    let revenueThisYear: Double
    /// Sum of appointment prices for pending and confirmed bookings (forecasted income pipeline).
    let pipelineRevenue: Double
}

struct ActivityItem: Identifiable {
    let id: String
    let type: String
    let description: String
    let clientName: String?
    let serviceName: String?
    let timestamp: Date
}

enum AppDataService {

    static func ensureBusiness(in context: ModelContext) -> BusinessProfile {
        var descriptor = FetchDescriptor<BusinessProfile>()
        descriptor.fetchLimit = 1
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        let business = BusinessProfile()
        context.insert(business)
        try? context.save()
        return business
    }

    static func clientSummary(_ client: Client) -> ClientSummary {
        let apts = client.appointments ?? []
        let completed = apts.filter { $0.status == .completed }
        let totalSpent = completed.reduce(0) { $0 + $1.price }
        let lastVisit = completed.map(\.startTime).max()
        return ClientSummary(
            totalAppointments: apts.count,
            totalSpent: totalSpent,
            lastVisit: lastVisit
        )
    }

    static func appointmentPrice(
        client: Client,
        service: Service,
        durationMinutes: Int
    ) -> Double {
        if let hourly = client.hourlyRate {
            return hourly * (Double(durationMinutes) / 60.0)
        }
        return service.price
    }

    @discardableResult
    static func createAppointment(
        in context: ModelContext,
        client: Client,
        service: Service,
        startTime: Date,
        durationMinutes: Int? = nil,
        notes: String? = nil,
        paymentStatus: PaymentStatus = .unpaid
    ) -> Appointment {
        let minutes = durationMinutes ?? service.durationMinutes
        let endTime = startTime.addingTimeInterval(TimeInterval(minutes * 60))
        let price = appointmentPrice(client: client, service: service, durationMinutes: minutes)
        let appointment = Appointment(
            startTime: startTime,
            endTime: endTime,
            client: client,
            service: service,
            price: price,
            notes: notes,
            paymentStatus: paymentStatus
        )
        context.insert(appointment)
        try? context.save()
        return appointment
    }

    static func dashboardStats(appointments: [Appointment], clientCount: Int) -> DashboardStats {
        let now = Date()
        let calendar = Calendar.current
        let todayStart = calendar.startOfDay(for: now)
        let todayEnd = calendar.date(byAdding: .day, value: 1, to: todayStart)!.addingTimeInterval(-1)
        let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))!
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: now))!
        let yearStart = calendar.date(from: calendar.dateComponents([.year], from: now))!

        let completed = appointments.filter { $0.status == .completed }
        let pipeline = appointments.filter { $0.status == .pending || $0.status == .confirmed }
        func revenue(for range: (Date, Date)) -> Double {
            completed
                .filter { $0.startTime >= range.0 && $0.startTime <= range.1 }
                .reduce(0) { $0 + $1.price }
        }

        return DashboardStats(
            todayAppointments: appointments.filter { $0.startTime >= todayStart && $0.startTime <= todayEnd }.count,
            thisWeekAppointments: appointments.filter { $0.startTime >= weekStart }.count,
            totalClients: clientCount,
            totalRevenue: completed.reduce(0) { $0 + $1.price },
            pendingCount: appointments.filter { $0.status == .pending }.count,
            confirmedCount: appointments.filter { $0.status == .confirmed }.count,
            completedCount: completed.count,
            cancelledCount: appointments.filter { $0.status == .cancelled }.count,
            revenueToday: revenue(for: (todayStart, todayEnd)),
            revenueThisWeek: revenue(for: (weekStart, now)),
            revenueThisMonth: revenue(for: (monthStart, now)),
            revenueThisYear: revenue(for: (yearStart, now)),
            pipelineRevenue: pipeline.reduce(0) { $0 + $1.price }
        )
    }

    static func upcomingAppointments(_ appointments: [Appointment], limit: Int = 10) -> [Appointment] {
        let now = Date()
        return appointments
            .filter { $0.startTime >= now && $0.status != .cancelled }
            .sorted { $0.startTime < $1.startTime }
            .prefix(limit)
            .map { $0 }
    }

    static func recentActivity(_ appointments: [Appointment], limit: Int = 10) -> [ActivityItem] {
        let sorted = appointments.sorted { $0.createdAt > $1.createdAt }.prefix(limit)
        return sorted.map { apt in
            let typeMap: [AppointmentStatus: String] = [
                .pending: "booked",
                .confirmed: "confirmed",
                .completed: "completed",
                .cancelled: "cancelled",
                .noShow: "cancelled",
            ]
            let type = typeMap[apt.status] ?? "booked"
            let serviceName = apt.service?.name ?? "service"
            let descriptions: [String: String] = [
                "booked": "New booking for \(serviceName)",
                "confirmed": "Appointment confirmed for \(serviceName)",
                "completed": "Completed \(serviceName)",
                "cancelled": "Cancelled \(serviceName) appointment",
            ]
            return ActivityItem(
                id: String(describing: apt.persistentModelID),
                type: type,
                description: descriptions[type] ?? "Appointment updated",
                clientName: apt.client?.displayName,
                serviceName: apt.service?.name,
                timestamp: apt.createdAt
            )
        }
    }

    static func hkTaxYearDates(from date: Date = .now) -> (start: Date, end: Date, label: String) {
        let calendar = Calendar.current
        let year = calendar.component(.month, from: date) >= 4
            ? calendar.component(.year, from: date)
            : calendar.component(.year, from: date) - 1
        var startComponents = DateComponents()
        startComponents.year = year
        startComponents.month = 4
        startComponents.day = 1
        let start = calendar.date(from: startComponents)!
        var endComponents = DateComponents()
        endComponents.year = year + 1
        endComponents.month = 3
        endComponents.day = 31
        endComponents.hour = 23
        endComponents.minute = 59
        endComponents.second = 59
        let end = calendar.date(from: endComponents)!
        let label = "\(year)/\(String(year + 1).suffix(2))"
        return (start, end, label)
    }
}
