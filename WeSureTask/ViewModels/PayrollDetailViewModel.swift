//
//  PayrollDetailViewModel.swift
//  WeSureTask
//

import Combine
import Foundation

/// Presents a single, immutable payroll for the detail screen.
///
/// All amounts are exposed pre-formatted so the view contains zero business
/// or formatting logic.
@MainActor
final class PayrollDetailViewModel: ObservableObject {

    // MARK: - Model

    /// The payroll being displayed.
    let payroll: Payroll

    // MARK: - Init

    init(payroll: Payroll) {
        self.payroll = payroll
    }

    // MARK: - Header

    /// Formatted creation date and time, e.g. `Jul 23, 2026 at 9:41 AM`.
    var formattedCreatedDate: String {
        payroll.createdDate.payrollDetailedString
    }

    /// The employees in their original entry order.
    var employees: [Employee] {
        payroll.employees
    }

    // MARK: - Summary

    /// Formatted sum of all gross wages.
    var formattedTotalWages: String {
        payroll.totalWages.asCurrency
    }

    /// Formatted sum of all taxes.
    var formattedTotalTaxes: String {
        payroll.totalTaxes.asCurrency
    }

    /// Formatted sum of all net pay.
    var formattedTotalNet: String {
        payroll.totalNet.asCurrency
    }

    /// The Total Taxes row is hidden when no employee owes any tax.
    var shouldShowTotalTaxes: Bool {
        payroll.totalTaxes > 0
    }
}
