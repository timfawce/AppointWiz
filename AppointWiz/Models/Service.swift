//
//  Service.swift
//  AppointWiz
//

import Foundation
import SwiftData

@Model
final class Service {
    var name: String
    var serviceDescription: String?
    var durationMinutes: Int
    var price: Double
    var currency: String
    var isActive: Bool
    var color: String?
    var createdAt: Date

    @Relationship(deleteRule: .nullify, inverse: \Appointment.service)
    var appointments: [Appointment]?

    init(
        name: String,
        serviceDescription: String? = nil,
        durationMinutes: Int = 60,
        price: Double = 0,
        currency: String = "HKD",
        isActive: Bool = true,
        color: String? = nil,
        createdAt: Date = .now
    ) {
        self.name = name
        self.serviceDescription = serviceDescription
        self.durationMinutes = durationMinutes
        self.price = price
        self.currency = currency
        self.isActive = isActive
        self.color = color
        self.createdAt = createdAt
    }
}
