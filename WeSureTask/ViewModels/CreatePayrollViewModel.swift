//
//  CreatePayrollViewModel.swift
//  WeSureTask
//

import Combine
import Foundation

// MARK: - Employee Draft

/// A mutable, form-friendly representation of an employee being entered.
///
/// Wages are kept as raw text so the user can type freely; validation and
/// conversion to `Double` happen through computed properties, giving the view
/// ready-made inline error messages.
struct EmployeeDraft: Identifiable, Equatable {

    let id = UUID()
    var name = ""
    var wagesText = ""
    var isExempt = false

    // MARK: Validation

    /// The name with surrounding whitespace removed.
    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Wages parsed from the text field, tolerant of a comma decimal
    /// separator. `nil` when the text is not a number.
    var wages: Double? {
        Double(wagesText.replacingOccurrences(of: ",", with: "."))
    }

    /// Inline error for the name field, or `nil` when valid.
    var nameValidationMessage: String? {
        trimmedName.isEmpty ? "Name is required" : nil
    }

    /// Inline error for the wages field, or `nil` when valid.
    var wageValidationMessage: String? {
        if wagesText.isEmpty { return "Wages are required" }
        guard let wages else { return "Enter a valid number" }
        return wages > 0 ? nil : "Wages must be greater than zero"
    }

    /// `true` when every field passes validation.
    var isValid: Bool {
        nameValidationMessage == nil && wageValidationMessage == nil
    }
}

// MARK: - View Model

/// Drives the create payroll form: draft employees, validation, and saving.
@MainActor
final class CreatePayrollViewModel: ObservableObject {

    // MARK: - Published State

    /// The employees being entered. Starts with one empty card so the user
    /// can begin typing immediately.
    @Published var drafts: [EmployeeDraft] = [EmployeeDraft()]
    @Published private(set) var isSaving = false
    @Published var activeError: AppError?

    // MARK: - Dependencies

    private let repository: PayrollRepositoryProtocol

    // MARK: - Init

    init(repository: PayrollRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - Derived State

    /// Save is allowed only when at least one employee exists, every draft is
    /// valid, and no save is already in flight.
    var canSave: Bool {
        !drafts.isEmpty && drafts.allSatisfy(\.isValid) && !isSaving
    }

    /// Live running total of the wages entered so far.
    var runningTotalWages: Double {
        drafts.compactMap(\.wages).reduce(0, +)
    }

    // MARK: - Draft Management

    /// Appends a fresh empty employee card.
    func addEmployee() {
        drafts.append(EmployeeDraft())
        HapticFeedback.lightImpact()
    }

    /// Removes the draft with the given identifier.
    func removeDraft(id: UUID) {
        drafts.removeAll { $0.id == id }
        HapticFeedback.lightImpact()
    }

    // MARK: - Saving

    /// Builds a ``Payroll`` from the drafts and persists it.
    /// - Returns: `true` on success so the view can dismiss itself.
    func savePayroll() async -> Bool {
        guard canSave else { return false }
        isSaving = true
        defer { isSaving = false }

        let payroll = Payroll(employees: drafts.map(Self.employee(from:)))
        do {
            try await repository.savePayroll(payroll)
            HapticFeedback.success()
            return true
        } catch let error as AppError {
            activeError = error
        } catch {
            activeError = .unknown
        }
        HapticFeedback.error()
        return false
    }

    // MARK: - Mapping

    /// Converts a validated draft into a domain ``Employee``.
    private static func employee(from draft: EmployeeDraft) -> Employee {
        Employee(
            name: draft.trimmedName,
            wages: draft.wages ?? 0,
            isExempt: draft.isExempt
        )
    }
}
