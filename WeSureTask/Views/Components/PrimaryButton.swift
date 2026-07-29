//
//  PrimaryButton.swift
//  WeSureTask
//

import SwiftUI

/// The app's primary call-to-action button.
///
/// A full-width, rounded, prominent button with an optional SF Symbol and a
/// built-in loading state that swaps the label for a spinner and disables
/// interaction while work is in flight.
struct PrimaryButton: View {

    // MARK: - Configuration

    let title: String
    var systemImage: String?
    var isLoading = false
    let action: () -> Void

    // MARK: - Body

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(isLoading ? "Saving…" : title)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .disabled(isLoading)
        .accessibilityLabel(isLoading ? "Saving" : title)
        .accessibilityHint(isLoading ? "Please wait" : "")
    }
}

// MARK: - Preview

#Preview("Primary Button") {
    VStack(spacing: 16) {
        PrimaryButton(title: "Create Payroll", systemImage: "plus") {}
        PrimaryButton(title: "Save Payroll", systemImage: "checkmark", isLoading: true) {}
        PrimaryButton(title: "Save Payroll", systemImage: "checkmark") {}
            .disabled(true)
    }
    .padding()
}
