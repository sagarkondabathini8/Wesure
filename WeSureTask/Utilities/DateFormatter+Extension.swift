//
//  DateFormatter+Extension.swift
//  WeSureTask
//

import Foundation

/// Cached date formatters used across the app.
///
/// `DateFormatter` instances are expensive to create, so they are built once
/// and reused everywhere payroll dates are displayed.
extension DateFormatter {

    // MARK: - Payroll Formatters

    /// Medium date, e.g. `Jul 23, 2026`. Used in list rows and search.
    static let payrollDate: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    /// Medium date with short time, e.g. `Jul 23, 2026 at 9:41 AM`.
    /// Used on the detail screen.
    static let payrollDateTime: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
}

// MARK: - Date Convenience

extension Date {

    /// The date formatted for payroll list rows, e.g. `Jul 23, 2026`.
    var payrollDisplayString: String {
        DateFormatter.payrollDate.string(from: self)
    }

    /// The date and time formatted for the payroll detail header.
    var payrollDetailedString: String {
        DateFormatter.payrollDateTime.string(from: self)
    }
}
