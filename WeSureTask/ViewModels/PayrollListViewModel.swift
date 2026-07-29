//
//  PayrollListViewModel.swift
//  WeSureTask
//

import Combine
import Foundation

/// Drives the payroll list screen: loading, search, sort, delete, and toasts.
///
/// Talks exclusively to ``PayrollRepositoryProtocol`` — it has no idea whether
/// data comes from the network or Core Data.
@MainActor
final class PayrollListViewModel: ObservableObject {

    // MARK: - Sort Order

    /// User-selectable ordering for the list.
    enum SortOrder: String, CaseIterable, Identifiable {
        case newestFirst = "Newest First"
        case oldestFirst = "Oldest First"

        var id: String { rawValue }
    }

    // MARK: - Published State

    @Published private(set) var payrolls: [Payroll] = []
    @Published private(set) var isLoading = false
    @Published var activeError: AppError?
    @Published var searchText = ""
    @Published var sortOrder: SortOrder = .newestFirst
    @Published var toastMessage: String?

    /// Set by the view when the user swipes to delete; drives the
    /// confirmation dialog.
    @Published var payrollPendingDeletion: Payroll?

    // MARK: - Dependencies

    private let repository: PayrollRepositoryProtocol

    // MARK: - Init

    init(repository: PayrollRepositoryProtocol) {
        self.repository = repository
    }

    // MARK: - Derived State

    /// Payrolls filtered by the search text (matched against the formatted
    /// creation date) and ordered by the selected sort order.
    var filteredPayrolls: [Payroll] {
        let filtered = searchText.isEmpty
            ? payrolls
            : payrolls.filter {
                $0.createdDate.payrollDisplayString
                    .localizedCaseInsensitiveContains(searchText)
            }
        return filtered.sorted {
            sortOrder == .newestFirst
                ? $0.createdDate > $1.createdDate
                : $0.createdDate < $1.createdDate
        }
    }

    /// `true` when there is genuinely nothing to show (not just a filtered-out
    /// search) and nothing is loading.
    var shouldShowEmptyState: Bool {
        payrolls.isEmpty && !isLoading
    }

    // MARK: - Loading

    /// Loads payrolls, showing the full-screen spinner on first load.
    func loadPayrolls() async {
        isLoading = payrolls.isEmpty
        defer { isLoading = false }
        await fetch()
    }

    /// Pull-to-refresh entry point — refreshes without the overlay spinner
    /// (the refresh control is already visible).
    func refresh() async {
        await fetch()
    }

    private func fetch() async {
        do {
            payrolls = try await repository.fetchPayrolls()
        } catch let error as AppError {
            activeError = error
        } catch {
            activeError = .unknown
        }
    }

    // MARK: - Deletion

    /// Deletes the given payroll (called after the user confirms in the
    /// dialog). The payroll is passed explicitly because SwiftUI clears
    /// `payrollPendingDeletion` when the dialog dismisses — before this
    /// async work runs.
    func delete(_ payroll: Payroll) async {
        payrollPendingDeletion = nil
        do {
            try await repository.deletePayroll(id: payroll.id)
            payrolls.removeAll { $0.id == payroll.id }
            toastMessage = "Payroll deleted"
            HapticFeedback.warning()
        } catch let error as AppError {
            activeError = error
        } catch {
            activeError = .unknown
        }
    }

    // MARK: - Save Callback

    /// Called by the list view after the create sheet saves successfully.
    func handlePayrollSaved() async {
        toastMessage = "Payroll saved"
        await fetch()
    }
}
