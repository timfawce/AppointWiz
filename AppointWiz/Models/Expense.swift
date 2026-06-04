//
//  Expense.swift
//  AppointWiz
//

import Foundation
import SwiftData

@Model
final class Expense {
    var category: String
    var expenseDescription: String?
    var amount: Double
    var expenseDate: Date
    var receiptData: Data?
    var createdAt: Date

    var business: BusinessProfile?

    init(
        category: String,
        expenseDescription: String? = nil,
        amount: Double,
        expenseDate: Date,
        receiptData: Data? = nil,
        business: BusinessProfile? = nil,
        createdAt: Date = .now
    ) {
        self.category = category
        self.expenseDescription = expenseDescription
        self.amount = amount
        self.expenseDate = expenseDate
        self.receiptData = receiptData
        self.business = business
        self.createdAt = createdAt
    }
}
