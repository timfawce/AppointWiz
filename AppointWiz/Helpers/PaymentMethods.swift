//
//  PaymentMethods.swift
//  AppointWiz
//

import Foundation

struct PaymentMethodOption: Identifiable {
    let id: String
    let label: String
    let description: String
}

enum PaymentMethods {
    static let options: [PaymentMethodOption] = [
        PaymentMethodOption(id: "cash", label: "Cash", description: "Paid in person with cash"),
        PaymentMethodOption(id: "payme", label: "PayMe", description: "HSBC PayMe — mobile P2P (Hong Kong)"),
        PaymentMethodOption(id: "mox", label: "Mox", description: "Mox Bank transfer / Mox Pay"),
        PaymentMethodOption(id: "wise", label: "Wise", description: "Wise — good for overseas clients"),
        PaymentMethodOption(id: "fps", label: "FPS", description: "Faster Payment System (轉數快)"),
        PaymentMethodOption(id: "bank_transfer", label: "Bank Transfer", description: "Traditional bank transfer"),
        PaymentMethodOption(id: "card_apple_pay", label: "Visa / Apple Pay", description: "Card or Apple Pay"),
    ]

    private static let legacyLabels: [String: String] = [
        "paypal": "PayPal",
        "wechat_pay": "WeChat Pay",
        "alipay": "AliPay",
        "apple_pay": "Visa / Apple Pay",
    ]

    static func label(for value: String?) -> String? {
        guard let value, !value.isEmpty else { return nil }
        if let found = options.first(where: { $0.id == value }) { return found.label }
        return legacyLabels[value] ?? value.replacingOccurrences(of: "_", with: " ").capitalized
    }

    static func description(for value: String?) -> String? {
        guard let value else { return nil }
        return options.first(where: { $0.id == value })?.description
    }
}
