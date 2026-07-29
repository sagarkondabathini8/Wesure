//
//  CurrencyFormatter.swift
//  WeSureTask
//

import Foundation

/// Formats monetary amounts consistently across the app.
///
/// Wraps a single cached `NumberFormatter` (formatters are expensive to
/// create) and falls back to a plain decimal string if formatting ever fails,
/// so the UI never shows a blank amount.
enum CurrencyFormatter {

    // MARK: - Cached Formatter

    private static let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = .current
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter
    }()

    // MARK: - API

    /// Returns a localized currency string, e.g. `$1,250.00`.
    static func string(from value: Double) -> String {
        formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
    }
}

// MARK: - Convenience

extension Double {

    /// The value formatted as a localized currency string.
    var asCurrency: String {
        CurrencyFormatter.string(from: self)
    }
}
