//
//  PayrollRowView.swift
//  WeSureTask
//

import SwiftUI

/// A single payroll row: creation date, employee count, and total amount.
struct PayrollRowView: View {

    // MARK: - Configuration

    let payroll: Payroll

    // MARK: - Body

    var body: some View {
        HStack(spacing: 14) {
            icon
            details
            Spacer(minLength: 8)
            total
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    // MARK: - Subviews

    private var icon: some View {
        Image("payroll")
            .scaledToFit()
            .font(.title3)
            .foregroundStyle(Color.accentColor)
           // .frame(width: 44, height: 44)
            
    }

    private var details: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(payroll.createdDate.payrollDisplayString)
                .font(.headline)
            Label("\(payroll.employeeCount) \(payroll.employeeCount == 1 ? "employee" : "employees")",
                  systemImage: "person.2")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var total: some View {
        Text(payroll.totalWages.asCurrency)
            .font(.headline)
            .monospacedDigit()
            .foregroundStyle(.primary)
    }

    // MARK: - Accessibility

    private var accessibilitySummary: String {
        let parts = [
            "Payroll from \(payroll.createdDate.payrollDisplayString)",
            "\(payroll.employeeCount) employees",
            "total \(payroll.totalWages.asCurrency)"
        ]
        return parts.joined(separator: ", ")
    }
}

// MARK: - Preview

#Preview("Payroll Row") {
    List {
        PayrollRowView(payroll: .sample)
    }
}
