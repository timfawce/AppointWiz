//
//  Client.swift
//  AppointWiz
//

import Foundation
import SwiftData

@Model
final class Client {
    var firstName: String
    var surname: String?
    var chineseName: String?
    var email: String?
    var mobile: String?
    var homePhone: String?
    var workPhone: String?
    var photoData: Data?
    var notes: String?
    var preferredPaymentMethod: String?
    var hourlyRate: Double?
    var createdAt: Date

    var addressLine1: String?
    var addressLine2: String?
    var addressCity: String?
    var addressState: String?
    var addressPostalCode: String?
    var addressCountryCode: String?

    var preferredLocationSameAsHome: Bool
    var preferredLine1: String?
    var preferredLine2: String?
    var preferredCity: String?
    var preferredState: String?
    var preferredPostalCode: String?
    var preferredCountryCode: String?

    var emergencyFirstName: String?
    var emergencySurname: String?
    var emergencyChineseName: String?
    var emergencyPhone: String?

    @Relationship(deleteRule: .cascade, inverse: \Appointment.client)
    var appointments: [Appointment]?

    init(
        firstName: String,
        surname: String? = nil,
        chineseName: String? = nil,
        email: String? = nil,
        mobile: String? = nil,
        homePhone: String? = nil,
        workPhone: String? = nil,
        photoData: Data? = nil,
        notes: String? = nil,
        preferredPaymentMethod: String? = nil,
        hourlyRate: Double? = nil,
        createdAt: Date = .now,
        addressLine1: String? = nil,
        addressLine2: String? = nil,
        addressCity: String? = nil,
        addressState: String? = nil,
        addressPostalCode: String? = nil,
        addressCountryCode: String? = CountryOptions.defaultCode,
        preferredLocationSameAsHome: Bool = false,
        preferredLine1: String? = nil,
        preferredLine2: String? = nil,
        preferredCity: String? = nil,
        preferredState: String? = nil,
        preferredPostalCode: String? = nil,
        preferredCountryCode: String? = nil,
        emergencyFirstName: String? = nil,
        emergencySurname: String? = nil,
        emergencyChineseName: String? = nil,
        emergencyPhone: String? = nil
    ) {
        self.firstName = firstName
        self.surname = surname
        self.chineseName = chineseName
        self.email = email
        self.mobile = mobile
        self.homePhone = homePhone
        self.workPhone = workPhone
        self.photoData = photoData
        self.notes = notes
        self.preferredPaymentMethod = preferredPaymentMethod
        self.hourlyRate = hourlyRate
        self.createdAt = createdAt
        self.addressLine1 = addressLine1
        self.addressLine2 = addressLine2
        self.addressCity = addressCity
        self.addressState = addressState
        self.addressPostalCode = addressPostalCode
        self.addressCountryCode = addressCountryCode
        self.preferredLocationSameAsHome = preferredLocationSameAsHome
        self.preferredLine1 = preferredLine1
        self.preferredLine2 = preferredLine2
        self.preferredCity = preferredCity
        self.preferredState = preferredState
        self.preferredPostalCode = preferredPostalCode
        self.preferredCountryCode = preferredCountryCode
        self.emergencyFirstName = emergencyFirstName
        self.emergencySurname = emergencySurname
        self.emergencyChineseName = emergencyChineseName
        self.emergencyPhone = emergencyPhone
    }
}

extension Client {
    var englishName: String {
        let parts = [firstName.trimmingCharacters(in: .whitespaces), surname?.trimmingCharacters(in: .whitespaces) ?? ""]
            .filter { !$0.isEmpty }
        return parts.joined(separator: " ")
    }

    var displayName: String {
        let cn = chineseName?.trimmingCharacters(in: .whitespaces) ?? ""
        let en = englishName
        if !cn.isEmpty, !en.isEmpty { return "\(cn) (\(en))" }
        if !cn.isEmpty { return cn }
        if !en.isEmpty { return en }
        return "Unnamed Client"
    }

    var initials: String {
        if let first = firstName.first {
            let second = surname?.first ?? chineseName?.first
            return ([first, second].compactMap { $0 }.map { String($0).uppercased() }).joined()
        }
        if let first = chineseName?.first { return String(first).uppercased() }
        return "?"
    }

    var primaryContactPhone: String? {
        [mobile, homePhone, workPhone]
            .compactMap { $0?.trimmingCharacters(in: .whitespaces) }
            .first { !$0.isEmpty }
    }

    var homeAddressLines: [String] {
        PostalAddress.home(from: self).displayLines()
    }

    var preferredLocationLines: [String] {
        if preferredLocationSameAsHome {
            return homeAddressLines
        }
        return PostalAddress.preferred(from: self).displayLines()
    }

    var formattedHomeAddress: String? {
        PostalAddress.home(from: self).formattedMultiline
    }

    var formattedPreferredLocation: String? {
        if preferredLocationSameAsHome {
            return formattedHomeAddress
        }
        return PostalAddress.preferred(from: self).formattedMultiline
    }

    var emergencyContactName: String? {
        let parts = [
            emergencyChineseName?.trimmingCharacters(in: .whitespaces) ?? "",
            [emergencyFirstName, emergencySurname]
                .compactMap { $0?.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
                .joined(separator: " "),
        ].filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    func matchesSearch(_ query: String) -> Bool {
        let q = query.lowercased()
        let fields: [String?] = [
            firstName, surname, chineseName, email, mobile, homePhone, workPhone,
            addressLine1, addressLine2, addressCity, addressState, addressPostalCode,
            preferredLine1, preferredCity,
            emergencyFirstName, emergencySurname, emergencyChineseName, emergencyPhone,
            CountryOptions.name(for: addressCountryCode),
        ]
        return fields.contains { $0?.lowercased().contains(q) ?? false }
    }
}
