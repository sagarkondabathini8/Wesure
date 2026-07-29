//
//  Payroll.swift
//  WeSureTask
//

import Foundation

/// A payroll run: a dated batch of employees and their pay.
///
/// Aggregated totals are computed properties that delegate to
/// ``TaxCalculator`` — the model itself carries no business rules.
nonisolated struct Payroll: Identifiable, Codable, Hashable {

    // MARK: - Stored Properties

    let id: UUID
    let createdDate: Date
    var employees: [Employee]

    // MARK: - Init

    init(id: UUID = UUID(), createdDate: Date = Date(), employees: [Employee]) {
        self.id = id
        self.createdDate = createdDate
        self.employees = employees
    }

    // MARK: - Derived Totals

    /// Number of employees included in this payroll.
    var employeeCount: Int {
        employees.count
    }

    /// Sum of gross wages for every employee.
    var totalWages: Double {
        TaxCalculator.totalWages(for: employees)
    }

    /// Sum of taxes for every employee.
    var totalTaxes: Double {
        TaxCalculator.totalTaxes(for: employees)
    }

    /// Sum of net pay for every employee.
    var totalNet: Double {
        TaxCalculator.totalNet(for: employees)
    }
}
