//
//  PreviewData.swift
//  WeSureTask
//

import Foundation

#if DEBUG

/// Deterministic sample data for SwiftUI previews.
///
/// Compiled only in DEBUG builds so nothing here ships in a release binary.
extension Payroll {

    /// A single representative payroll covering all tax branches:
    /// taxable, exempt, and below the taxable threshold.
    static let sample = Payroll(
        createdDate: Date(timeIntervalSince1970: 1_752_000_000),
        employees: [
            Employee(name: "Amelia Carter", wages: 2_400, isExempt: false),
            Employee(name: "Noah Patel", wages: 1_000, isExempt: false),
            Employee(name: "Sofia Alvarez", wages: 3_150, isExempt: true),
            Employee(name: "Liam O'Brien", wages: 780.50, isExempt: false)
        ]
    )

    /// A small list of payrolls for list-style previews.
    static let sampleList: [Payroll] = [
        sample,
        Payroll(
            createdDate: Date(timeIntervalSince1970: 1_749_000_000),
            employees: [
                Employee(name: "Maya Chen", wages: 1_850, isExempt: false),
                Employee(name: "Ethan Brooks", wages: 950, isExempt: false)
            ]
        ),
        Payroll(
            createdDate: Date(timeIntervalSince1970: 1_746_000_000),
            employees: [
                Employee(name: "Olivia Novak", wages: 5_200, isExempt: true)
            ]
        )
    ]
}

#endif
