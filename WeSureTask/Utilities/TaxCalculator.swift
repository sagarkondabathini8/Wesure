//
//  TaxCalculator.swift
//  WeSureTask
//

import Foundation

/// Central place for every payroll-related business calculation.
///
/// Keeping the rules here (instead of inside models or views) gives a single,
/// easily testable source of truth for the tax policy:
/// - An employee is taxed at ``taxRate`` only when their wages are **strictly
///   greater than** ``taxableWageThreshold`` *and* they are not tax exempt.
/// - Otherwise the tax is zero.
nonisolated enum TaxCalculator {

    // MARK: - Policy Constants

    /// Wages must exceed this amount before any tax applies.
    static let taxableWageThreshold: Double = 1_000

    /// Flat tax rate (5%) applied to the full wage amount once taxable.
    static let taxRate: Double = 0.05

    // MARK: - Employee Calculations

    /// Calculates the tax owed for a single employee.
    /// - Parameters:
    ///   - wages: The employee's gross wages.
    ///   - isExempt: Whether the employee is tax exempt.
    /// - Returns: `wages * 5%` when `wages > 1000` and the employee is not
    ///   exempt; `0` in every other case.
    static func tax(forWages wages: Double, isExempt: Bool) -> Double {
        guard wages > taxableWageThreshold, !isExempt else { return 0 }
        return wages * taxRate
    }

    /// Calculates the net (take-home) pay for a single employee.
    static func net(forWages wages: Double, isExempt: Bool) -> Double {
        wages - tax(forWages: wages, isExempt: isExempt)
    }

    // MARK: - Payroll Aggregations

    /// Sum of gross wages across all employees.
    static func totalWages(for employees: [Employee]) -> Double {
        employees.reduce(0) { $0 + $1.wages }
    }

    /// Sum of taxes across all employees.
    static func totalTaxes(for employees: [Employee]) -> Double {
        employees.reduce(0) { $0 + $1.taxes }
    }

    /// Sum of net pay across all employees.
    static func totalNet(for employees: [Employee]) -> Double {
        employees.reduce(0) { $0 + $1.net }
    }
}
