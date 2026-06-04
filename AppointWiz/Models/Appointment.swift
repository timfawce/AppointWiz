//
//  Appointment.swift
//  AppointWiz
//

import Foundation
import SwiftData

@Model
final class Appointment {
    var startTime: Date
    var endTime: Date
    var statusRaw: String
    var price: Double
    var notes: String?
    var paymentStatusRaw: String
    var createdAt: Date

    var client: Client?
    var service: Service?

    var status: AppointmentStatus {
        get { AppointmentStatus(rawValue: statusRaw) ?? .pending }
        set { statusRaw = newValue.rawValue }
    }

    var paymentStatus: PaymentStatus {
        get { PaymentStatus(rawValue: paymentStatusRaw) ?? .unpaid }
        set { paymentStatusRaw = newValue.rawValue }
    }

    init(
        startTime: Date,
        endTime: Date,
        client: Client,
        service: Service,
        status: AppointmentStatus = .pending,
        price: Double,
        notes: String? = nil,
        paymentStatus: PaymentStatus = .unpaid,
        createdAt: Date = .now
    ) {
        self.startTime = startTime
        self.endTime = endTime
        self.statusRaw = status.rawValue
        self.price = price
        self.notes = notes
        self.paymentStatusRaw = paymentStatus.rawValue
        self.createdAt = createdAt
        self.client = client
        self.service = service
    }
}
