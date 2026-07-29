//
//  EmployeeBreakdownRow.swift
//  WeSureTask
//

import SwiftUI

/// Detail-screen row showing one employee's full pay breakdown:
/// name, gross wages, taxes, and net pay.
struct EmployeeBreakdownRow: View {

    // MARK: - Configuration

    let employee: Employee

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header
            amounts
        }
        .padding(.vertical, 6)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }

    // MARK: - Subviews

    private var header: some View {
        HStack(spacing: 8) {
            Text(employee.name)
                .font(.headline)
            if employee.isExempt {
                Text("Exempt")
                    .font(.caption2.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.orange.opacity(0.15), in: Capsule())
                    .foregroundStyle(.orange)
            }
            Spacer()
        }
    }

    private var amounts: some View {
        HStack(spacing: 0) {
            amountColumn(title: "Total Wages", value: employee.wages.asCurrency)
            amountColumn(title: "Taxes", value: employee.taxes.asCurrency)
            amountColumn(title: "Net", value: employee.net.asCurrency, isProminent: true)
        }
    }

    private func amountColumn(title: String, value: String, isProminent: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.subheadline.weight(isProminent ? .semibold : .regular))
                .foregroundStyle(isProminent ? Color.accentColor : .primary)
                .monospacedDigit()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Accessibility

    private var accessibilitySummary: String {
        let exemptSuffix = employee.isExempt ? ", tax exempt" : ""
        let parts = [
            "\(employee.name)\(exemptSuffix)",
            "wages \(employee.wages.asCurrency)",
            "taxes \(employee.taxes.asCurrency)",
            "net \(employee.net.asCurrency)"
        ]
        return parts.joined(separator: ", ")
    }
}

// MARK: - Preview

#Preview("Employee Breakdown") {
    List {
        EmployeeBreakdownRow(employee: Employee(name: "Amelia Carter", wages: 2_400, isExempt: false))
        EmployeeBreakdownRow(employee: Employee(name: "Sofia Alvarez", wages: 3_150, isExempt: true))
    }
}
