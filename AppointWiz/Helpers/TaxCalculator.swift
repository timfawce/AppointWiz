//
//  TaxCalculator.swift
//  AppointWiz
//

import Foundation

enum TaxCalculator {
    static let hkBasicAllowance = 132_000.0
    static let mpfMinIncome = 7_100.0
    static let mpfMaxRelevant = 30_000.0
    static let mpfMaxMonthly = 1_500.0

    static func progressiveTax(netChargeable: Double) -> Double {
        guard netChargeable > 0 else { return 0 }
        let brackets: [(limit: Double, rate: Double)] = [
            (50_000, 0.02), (50_000, 0.06), (50_000, 0.10), (50_000, 0.14), (.infinity, 0.17),
        ]
        var tax = 0.0
        var remaining = netChargeable
        for bracket in brackets {
            guard remaining > 0 else { break }
            let taxable = bracket.limit.isInfinite ? remaining : min(remaining, bracket.limit)
            tax += taxable * bracket.rate
            remaining -= taxable
        }
        return tax
    }

    static func estimatedTax(netIncome: Double) -> Double {
        let netChargeable = max(0, netIncome - hkBasicAllowance)
        let progressive = progressiveTax(netChargeable: netChargeable)
        let standard = max(0, netIncome * 0.15)
        return max(0, min(progressive, standard))
    }

    static func mpfContributions(monthlyIncome: Double) -> (monthly: Double, annual: Double, exempt: Bool) {
        guard monthlyIncome >= mpfMinIncome else {
            return (0, 0, true)
        }
        let relevant = min(monthlyIncome, mpfMaxRelevant)
        let monthly = min(relevant * 0.05, mpfMaxMonthly)
        return (monthly, monthly * 12, false)
    }
}
