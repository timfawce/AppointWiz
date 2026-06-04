//
//  Client.swift
//  AppointWiz
//

import Foundation
import SwiftData

@Model
final class Client {
    var name: String
    var email: String?
    var phone: String?
    var notes: String?
    var preferredPaymentMethod: String?
    var hourlyRate: Double?
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \Appointment.client)
    var appointments: [Appointment]?

    init(
        name: String,
        email: String? = nil,
        phone: String? = nil,
        notes: String? = nil,
        preferredPaymentMethod: String? = nil,
        hourlyRate: Double? = nil,
        createdAt: Date = .now
    ) {
        self.name = name
        self.email = email
        self.phone = phone
        self.notes = notes
        self.preferredPaymentMethod = preferredPaymentMethod
        self.hourlyRate = hourlyRate
        self.createdAt = createdAt
    }
}
