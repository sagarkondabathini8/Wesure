//
//  PayrollEmptyStateView.swift
//  WeSureTask
//

import SwiftUI

/// Friendly empty state shown when no payrolls exist yet.
///
/// SF Symbol illustration, a short explanation, and a prominent call to
/// action that opens the create payroll flow.
struct PayrollEmptyStateView: View {

    // MARK: - Configuration

    /// Invoked when the user taps **Create Payroll**.
    let onCreate: () -> Void

    // MARK: - Body

    var body: some View {
        VStack(spacing: 20) {
            illustration
            message
            PrimaryButton(title: "Create Payroll", systemImage: "plus", action: onCreate)
                .frame(maxWidth: 280)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .contain)
    }

    // MARK: - Subviews

    private var illustration: some View {
        Image("payroll")
            .font(.system(size: 64, weight: .light))
            .foregroundStyle(Color.accentColor.gradient)
            .symbolEffect(.pulse, options: .repeat(2))
            .accessibilityHidden(true)
    }

    private var message: some View {
        VStack(spacing: 8) {
            Text("No Payrolls Yet")
                .font(.title2.bold())
            Text("Create your first payroll to start tracking wages, taxes, and net pay.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
    }
}

// MARK: - Preview

#Preview("Empty State") {
    PayrollEmptyStateView {}
}
