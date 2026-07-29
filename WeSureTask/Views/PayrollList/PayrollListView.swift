//
//  PayrollListView.swift
//  WeSureTask
//

import SwiftUI

/// Screen 1 — the payroll list.
///
/// Shows every payroll with pull-to-refresh, date search, newest/oldest
/// sorting, swipe-to-delete with confirmation, an empty state, loading and
/// error states, and navigation to detail and create flows.
struct PayrollListView: View {

    // MARK: - Dependencies & State

    @EnvironmentObject private var container: AppDependencyContainer
    @StateObject private var viewModel: PayrollListViewModel
    @State private var isPresentingCreateSheet = false

    // MARK: - Init

    /// - Parameter container: Composition root used to build the view model.
    init(container: AppDependencyContainer) {
        _viewModel = StateObject(wrappedValue: container.makePayrollListViewModel())
    }

    // MARK: - Body

    var body: some View {
        NavigationStack {
            content
                .navigationTitle("Payrolls")
                .navigationDestination(for: Payroll.self) { payroll in
                    PayrollDetailView(viewModel: container.makePayrollDetailViewModel(for: payroll))
                }
                .toolbar { toolbarContent }
                .searchable(text: $viewModel.searchText, prompt: "Search by date (e.g. Jul 23)")
        }
        .task { await viewModel.loadPayrolls() }
        .sheet(isPresented: $isPresentingCreateSheet) { createSheet }
        .toast(message: $viewModel.toastMessage)
        .alert(item: $viewModel.activeError) { error in
            Alert(
                title: Text("Something Went Wrong"),
                message: Text(error.localizedDescription),
                dismissButton: .default(Text("OK"))
            )
        }
        .confirmationDialog(
            "Delete this payroll?",
            isPresented: deletionDialogBinding,
            titleVisibility: .visible,
            presenting: viewModel.payrollPendingDeletion
        ) { payroll in
            Button("Delete", role: .destructive) {
                Task { await viewModel.delete(payroll) }
            }
        } message: { payroll in
            Text("The payroll from \(payroll.createdDate.payrollDisplayString) will be permanently removed.")
        }
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading {
            loadingView
        } else if viewModel.shouldShowEmptyState {
            PayrollEmptyStateView { isPresentingCreateSheet = true }
        } else {
            payrollList
        }
    }

    private var payrollList: some View {
        List {
            if viewModel.filteredPayrolls.isEmpty {
                ContentUnavailableView.search(text: viewModel.searchText)
            } else {
                payrollRows
            }
        }
        .listStyle(.insetGrouped)
        .animation(.default, value: viewModel.filteredPayrolls)
        .refreshable { await viewModel.refresh() }
    }

    private var payrollRows: some View {
        ForEach(viewModel.filteredPayrolls) { payroll in
            NavigationLink(value: payroll) {
                PayrollRowView(payroll: payroll)
            }
            .swipeActions(edge: .trailing) {
                Button(role: .destructive) {
                    viewModel.payrollPendingDeletion = payroll
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
        }
    }

    private var loadingView: some View {
        ProgressView("Loading payrolls…")
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .accessibilityLabel("Loading payrolls")
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            sortMenu
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                isPresentingCreateSheet = true
            } label: {
                Label("Create Payroll", systemImage: "plus")
            }
            .accessibilityLabel("Create payroll")
        }
    }

    private var sortMenu: some View {
        Menu {
            Picker("Sort Order", selection: $viewModel.sortOrder.animation()) {
                ForEach(PayrollListViewModel.SortOrder.allCases) { order in
                    Text(order.rawValue).tag(order)
                }
            }
        } label: {
            Label("Sort", systemImage: "arrow.up.arrow.down")
        }
        .accessibilityLabel("Sort payrolls")
    }

    // MARK: - Sheets & Bindings

    private var createSheet: some View {
        CreatePayrollView(viewModel: container.makeCreatePayrollViewModel()) {
            Task { await viewModel.handlePayrollSaved() }
        }
    }

    /// Bridges the optional pending payroll into the dialog's Bool binding.
    private var deletionDialogBinding: Binding<Bool> {
        Binding(
            get: { viewModel.payrollPendingDeletion != nil },
            set: { if !$0 { viewModel.payrollPendingDeletion = nil } }
        )
    }
}

// MARK: - Preview

#Preview("Payroll List") {
    PayrollListView(container: .preview)
        .environmentObject(AppDependencyContainer.preview)
}
