//
//  AppEnums.swift
//  AppointWiz
//

import Foundation

enum AppointmentStatus: String, Codable, CaseIterable {
    case pending
    case confirmed
    case completed
    case cancelled
    case noShow = "no_show"

    var label: String {
        switch self {
        case .noShow: return "no show"
        default: return rawValue
        }
    }
}

enum PaymentStatus: String, Codable, CaseIterable {
    case unpaid
    case paid
    case refunded
}

enum ThemePreference: String, CaseIterable {
    case light
    case dark
    case system
}
