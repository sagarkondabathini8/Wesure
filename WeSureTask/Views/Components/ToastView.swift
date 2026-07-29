//
//  ToastView.swift
//  WeSureTask
//

import SwiftUI

/// A small capsule banner used for transient confirmations
/// (e.g. “Payroll saved”). Presented via the `.toast(message:)` modifier.
struct ToastView: View {

    // MARK: - Configuration

    let message: String

    // MARK: - Body

    var body: some View {
        Label(message, systemImage: "checkmark.circle.fill")
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(.regularMaterial, in: Capsule())
            .overlay(Capsule().strokeBorder(.quaternary))
            .shadow(color: .black.opacity(0.12), radius: 10, y: 4)
            .accessibilityAddTraits(.updatesFrequently)
    }
}

// MARK: - Preview

#Preview("Toast") {
    ToastView(message: "Payroll saved")
        .padding()
}
