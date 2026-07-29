//
//  EmployeeCard.swift
//  WeSureTask
//

import SwiftUI

/// Editable card for a single employee on the create payroll form.
///
/// Contains the name field, a decimal-pad wages field, and a tax-exempt
/// toggle, each with inline validation messages driven by ``EmployeeDraft``.
struct EmployeeCard: View {

    // MARK: - Configuration

    @Binding var draft: EmployeeDraft
    let index: Int
    /// Invoked when the user removes this card.
    let onDelete: () -> Void

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            nameField
            wagesField
            exemptToggle
        }
        .padding(20)
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Employee \(index + 1)")
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Label("Employee \(index + 1)", systemImage: "person.circle.fill")
                .font(.headline)
                .foregroundStyle(Color.accentColor)
            Spacer()
            Button(role: .destructive, action: onDelete) {
                Image(systemName: "trash")
                    .font(.subheadline)
            }
            .accessibilityLabel("Remove employee \(index + 1)")
        }
    }

    // MARK: - Fields

    private var nameField: some View {
        VStack(alignment: .leading, spacing: 6) {
            TextField("Name", text: $draft.name)
                .textContentType(.name)
                .autocorrectionDisabled()
                .fieldBackground()
                .accessibilityLabel("Employee name")
            validationMessage(draft.nameValidationMessage)
        }
    }

    private var wagesField: some View {
        VStack(alignment: .leading, spacing: 6) {
            TextField("Wages", text: $draft.wagesText)
                .keyboardType(.decimalPad)
                .fieldBackground()
                .accessibilityLabel("Employee wages")
            validationMessage(draft.wageValidationMessage)
        }
    }

    private var exemptToggle: some View {
        Toggle(isOn: $draft.isExempt) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tax Exempt")
                    .font(.subheadline.weight(.medium))
                Text("Exempt employees pay no tax")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .tint(Color.accentColor)
        .accessibilityHint("When on, no tax is withheld for this employee")
    }

    // MARK: - Validation

    /// Renders an inline validation message, or nothing when valid.
    @ViewBuilder
    private func validationMessage(_ message: String?) -> some View {
        if let message {
            Label(message, systemImage: "exclamationmark.circle")
                .font(.caption)
                .foregroundStyle(.red)
                .transition(.opacity)
        }
    }
}

// MARK: - Field Styling

private extension View {

    /// Shared rounded background for the card's text fields.
    func fieldBackground() -> some View {
        self
            .padding(12)
            .background(.background, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(.quaternary)
            )
    }
}

// MARK: - Preview

#Preview("Employee Card") {
    struct PreviewWrapper: View {
        @State private var draft = EmployeeDraft()
        var body: some View {
            EmployeeCard(draft: $draft, index: 0) {}
                .padding()
        }
    }
    return PreviewWrapper()
}
