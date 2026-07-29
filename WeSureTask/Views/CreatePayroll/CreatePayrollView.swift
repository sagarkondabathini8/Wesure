//
//  CreatePayrollView.swift
//  WeSureTask
//

import SwiftUI

/// Screen 2 — the create payroll form.
///
/// Lets the user add unlimited employee cards, validates every field inline,
/// disables Save until the form is valid, and dismisses the keyboard through
/// a toolbar **Done** button.
struct CreatePayrollView: View {

    // MARK: - Dependencies & State

    @StateObject private var viewModel: CreatePayrollViewModel
    @Environment(\.dismiss) private var dismiss

    /// Invoked after a successful save, just before the sheet dismisses.
    private let onSaved: () -> Void

    // MARK: - Init

    init(viewModel: CreatePayrollViewModel, onSaved: @escaping () -> Void) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.onSaved = onSaved
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    employeeCards
                    addEmployeeButton
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("New Payroll")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .safeAreaInset(edge: .bottom) { saveBar }
            .interactiveDismissDisabled(viewModel.isSaving)
            .alert(item: $viewModel.activeError) { error in
                Alert(
                    title: Text("Couldn't Save"),
                    message: Text(error.localizedDescription),
                    dismissButton: .default(Text("OK"))
                )
            }
        }
    }

    // MARK: - Employee Cards

    private var employeeCards: some View {
        ForEach($viewModel.drafts) { $draft in
            EmployeeCard(
                draft: $draft,
                index: index(of: draft.id)
            ) {
                withAnimation(.spring(duration: 0.3)) {
                    viewModel.removeDraft(id: draft.id)
                }
            }
            .transition(.asymmetric(
                insertion: .scale(scale: 0.95).combined(with: .opacity),
                removal: .opacity
            ))
        }
    }

    private var addEmployeeButton: some View {
        Button {
            withAnimation(.spring(duration: 0.3)) {
                viewModel.addEmployee()
            }
        } label: {
            Label("Add Employee", systemImage: "plus.circle.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .buttonStyle(.bordered)
        .accessibilityHint("Adds another employee card to this payroll")
    }

    // MARK: - Save Bar

    /// Pinned bottom bar with the running total and the Save button.
    private var saveBar: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Running Total")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(viewModel.runningTotalWages.asCurrency)
                    .font(.headline)
                    .monospacedDigit()
            }
            PrimaryButton(title: "Save Payroll", systemImage: "checkmark", isLoading: viewModel.isSaving) {
                Task { await save() }
            }
            .disabled(!viewModel.canSave)
        }
        .padding()
        .background(.bar)
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button("Cancel") { dismiss() }
                .disabled(viewModel.isSaving)
        }
        ToolbarItemGroup(placement: .keyboard) {
            Spacer()
            Button("Done") { dismissKeyboard() }
                .fontWeight(.semibold)
        }
    }

    // MARK: - Actions

    /// Saves the payroll, then notifies the parent and dismisses on success.
    private func save() async {
        dismissKeyboard()
        guard await viewModel.savePayroll() else { return }
        onSaved()
        dismiss()
    }

    /// Stable index for a draft, used for the card's "Employee N" header.
    private func index(of id: UUID) -> Int {
        viewModel.drafts.firstIndex { $0.id == id } ?? 0
    }
}

// MARK: - Preview

#Preview("Create Payroll") {
    CreatePayrollView(viewModel: AppDependencyContainer.preview.makeCreatePayrollViewModel()) {}
}
