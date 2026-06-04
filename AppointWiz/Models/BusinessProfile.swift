//
//  BusinessProfile.swift
//  AppointWiz
//

import Foundation
import SwiftData

@Model
final class BusinessProfile {
    var name: String
    var businessDescription: String?
    var phone: String?
    var email: String?
    var address: String?
    var website: String?
    var timezone: String
    var currency: String
    var phoneCountry: String
    var paymePhone: String?
    var firstName: String?
    var lastName: String?
    var photoData: Data?
    var createdAt: Date

    init(
        name: String = "My Business",
        businessDescription: String? = nil,
        phone: String? = nil,
        email: String? = nil,
        address: String? = nil,
        website: String? = nil,
        timezone: String = "Asia/Hong_Kong",
        currency: String = "HKD",
        phoneCountry: String = "HK",
        paymePhone: String? = nil,
        firstName: String? = nil,
        lastName: String? = nil,
        photoData: Data? = nil,
        createdAt: Date = .now
    ) {
        self.name = name
        self.businessDescription = businessDescription
        self.phone = phone
        self.email = email
        self.address = address
        self.website = website
        self.timezone = timezone
        self.currency = currency
        self.phoneCountry = phoneCountry
        self.paymePhone = paymePhone
        self.firstName = firstName
        self.lastName = lastName
        self.photoData = photoData
        self.createdAt = createdAt
    }
}
