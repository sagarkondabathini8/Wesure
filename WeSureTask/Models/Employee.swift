//
//  Employee.swift
//  WeSureTask
//

import Foundation

/// A single employee entry inside a payroll.
///
/// Value type used across the app (UI, networking, persistence mapping).
/// All derived amounts are delegated to ``TaxCalculator`` so the model stays
/// free of business rules.
nonisolated struct Employee: Identifiable, Codable, Hashable {

    // MARK: - Stored Properties

    let id: UUID
    var name: String
    var wages: Double
    var isExempt: Bool

    // MARK: - Init

    init(id: UUID = UUID(), name: String, wages: Double, isExempt: Bool) {
        self.id = id
        self.name = name
        self.wages = wages
        self.isExempt = isExempt
    }

    // MARK: - Derived Amounts

    /// Tax owed by this employee, per the payroll tax policy.
    var taxes: Double {
        TaxCalculator.tax(forWages: wages, isExempt: isExempt)
    }

    /// Take-home pay after taxes.
    var net: Double {
        TaxCalculator.net(forWages: wages, isExempt: isExempt)
    }
}
