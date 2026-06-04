//
//  SeedDataService.swift
//  AppointWiz
//

import Foundation
import SwiftData

enum SeedDataService {

    private struct DemoClient {
        let firstName: String
        let surname: String
        let chineseName: String
        let email: String
        let mobile: String
        let notes: String
        let hourlyRate: Double?
        let preferredPaymentMethod: String?
    }

    private static let demoClients: [DemoClient] = [
        DemoClient(firstName: "Mei Ling", surname: "Chan", chineseName: "陳美玲", email: "meiling.chan@email.com", mobile: "+852 9123 4567", notes: "DSE student — Admiralty", hourlyRate: 500, preferredPaymentMethod: "payme"),
        DemoClient(firstName: "Ka Ho", surname: "Wong", chineseName: "黃家豪", email: "kaho.wong@email.com", mobile: "+852 6234 8910", notes: "Form 5 — Kowloon Tong", hourlyRate: 500, preferredPaymentMethod: "fps"),
        DemoClient(firstName: "Sze Man", surname: "Lee", chineseName: "李詩敏", email: "szeman.lee@email.com", mobile: "+852 5112 3344", notes: "English focus — Sha Tin", hourlyRate: 550, preferredPaymentMethod: "bank_transfer"),
        DemoClient(firstName: "Hiu Tung", surname: "Cheung", chineseName: "張曉彤", email: "hiutung.c@email.com", mobile: "+852 9876 1200", notes: "Primary — Tai Koo", hourlyRate: 450, preferredPaymentMethod: "cash"),
        DemoClient(firstName: "Chun Kit", surname: "Lam", chineseName: "林俊傑", email: "chunkit.lam@email.com", mobile: "+852 6011 7788", notes: "Maths intensive — Mong Kok", hourlyRate: 500, preferredPaymentMethod: "mox"),
        DemoClient(firstName: "Yi Lam", surname: "Ng", chineseName: "吳依琳", email: "yilam.ng@email.com", mobile: "+852 9444 5566", notes: "Trial booked via referral", hourlyRate: 480, preferredPaymentMethod: "wise"),
        DemoClient(firstName: "Pak Kwan", surname: "Ho", chineseName: "何柏鈞", email: "pak.kwan.ho@email.com", mobile: "+852 5333 2211", notes: "Secondary — Tsuen Wan", hourlyRate: 500, preferredPaymentMethod: "card_apple_pay"),
        DemoClient(firstName: "Wai Yin", surname: "Tsang", chineseName: "曾慧妍", email: "waiyin.tsang@email.com", mobile: "+852 6789 0033", notes: "Saturday preferred — Causeway Bay", hourlyRate: 480, preferredPaymentMethod: "payme"),
        DemoClient(firstName: "Lok Hin", surname: "Mak", chineseName: "麥樂軒", email: "lokhin.mak@email.com", mobile: "+852 9222 8811", notes: "DSE 2026 — Tuen Mun", hourlyRate: 750, preferredPaymentMethod: "fps"),
        DemoClient(firstName: "Hoi Lam", surname: "Yeung", chineseName: "楊凱琳", email: "hoilam.yeung@email.com", mobile: "+852 6123 9900", notes: "PayMe preferred — Central", hourlyRate: 500, preferredPaymentMethod: "payme"),
    ]

    private static let appointmentSlots: [(dayOffset: Int, hour: Int, minute: Int)] = [
        (0, 10, 0),
        (2, 14, 30),
        (4, 11, 0),
    ]

    /// Inserts demo services, 10 clients, and 3 appointments each for the upcoming calendar week.
    @discardableResult
    static func seedDemoData(in context: ModelContext) throws -> (clients: Int, appointments: Int) {
        let business = AppDataService.ensureBusiness(in: context)
        business.name = business.name == "My Business" ? "Bright Minds Tutoring" : business.name
        business.firstName = business.firstName ?? "Tim"
        business.currency = "HKD"
        business.phoneCountry = "HK"
        business.paymePhone = business.paymePhone ?? "+852 9123 0000"

        let services = try ensureDemoServices(in: context)
        guard !services.isEmpty else { return (0, 0) }

        let weekStart = startOfNextCalendarWeek()
        var clientCount = 0
        var appointmentCount = 0

        for (index, demo) in demoClients.enumerated() {
            let client = Client(
                firstName: demo.firstName,
                surname: demo.surname,
                chineseName: demo.chineseName,
                email: demo.email,
                mobile: demo.mobile,
                homePhone: demo.mobile,
                notes: demo.notes,
                preferredPaymentMethod: demo.preferredPaymentMethod,
                hourlyRate: demo.hourlyRate,
                addressCountryCode: CountryOptions.defaultCode,
                preferredLocationSameAsHome: true
            )
            context.insert(client)
            clientCount += 1

            for (slotIndex, slot) in appointmentSlots.enumerated() {
                guard let day = Calendar.current.date(byAdding: .day, value: slot.dayOffset, to: weekStart) else { continue }
                var components = Calendar.current.dateComponents([.year, .month, .day], from: day)
                components.hour = slot.hour + (index % 2)
                components.minute = slot.minute
                guard let startTime = Calendar.current.date(from: components) else { continue }

                let service = services[(index + slotIndex) % services.count]
                let payment: PaymentStatus = slotIndex == 1 ? .paid : .unpaid
                let status: AppointmentStatus = slotIndex == 0 ? .confirmed : .pending

                let apt = AppDataService.createAppointment(
                    in: context,
                    client: client,
                    service: service,
                    startTime: startTime,
                    notes: "Demo booking \(slotIndex + 1)/3 — \(demo.notes)",
                    paymentStatus: payment
                )
                apt.status = status
                appointmentCount += 1
            }
        }

        try context.save()
        return (clientCount, appointmentCount)
    }

    /// Seeds only when there are no clients yet (first launch).
    static func seedIfEmpty(in context: ModelContext) {
        let descriptor = FetchDescriptor<Client>()
        let count = (try? context.fetchCount(descriptor)) ?? 0
        guard count == 0 else { return }
        try? seedDemoData(in: context)
    }

    private static func ensureDemoServices(in context: ModelContext) throws -> [Service] {
        let existing = try context.fetch(FetchDescriptor<Service>())
        if !existing.isEmpty { return existing.filter(\.isActive) }

        let defaults: [(String, Int, Double, String)] = [
            ("English Tutoring", 60, 500, "#E8956D"),
            ("Mathematics", 90, 600, "#5B8DB8"),
            ("DSE Exam Prep", 120, 800, "#9B7EBD"),
            ("Primary Homework Help", 60, 450, "#6BAA8E"),
        ]

        var created: [Service] = []
        for item in defaults {
            let service = Service(
                name: item.0,
                durationMinutes: item.1,
                price: item.2,
                currency: "HKD",
                color: item.3
            )
            context.insert(service)
            created.append(service)
        }
        return created
    }

    /// Monday 00:00 at the start of the calendar week after the current one.
    static func startOfNextCalendarWeek(from date: Date = .now) -> Date {
        let calendar = Calendar.current
        let mondayThisWeek = mondayOnOrBefore(date, calendar: calendar)
        return calendar.date(byAdding: .day, value: 7, to: mondayThisWeek) ?? mondayThisWeek
    }

    private static func mondayOnOrBefore(_ date: Date, calendar: Calendar) -> Date {
        let startOfDay = calendar.startOfDay(for: date)
        let weekday = calendar.component(.weekday, from: date)
        let daysBack = (weekday + 5) % 7
        return calendar.date(byAdding: .day, value: -daysBack, to: startOfDay) ?? startOfDay
    }
}
