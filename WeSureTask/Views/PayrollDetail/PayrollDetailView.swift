//
//  PayrollDetailView.swift
//  WeSureTask
//

import SwiftUI

/// Screen 3 — the payroll detail.
///
/// Lists every employee with their wages, taxes, and net pay, followed by a
/// payroll summary card. The Total Taxes row is hidden when no tax was owed.
struct PayrollDetailView: View {

    // MARK: - Dependencies

    @StateObject private var viewModel: PayrollDetailViewModel

    // MARK: - Init

    init(viewModel: PayrollDetailViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    // MARK: - Body

    var body: some View {
        List {
            employeesSection
            summarySection
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Payroll Detail")
        .navigationBarTitleDisplayMode(.large)
    }

    // MARK: - Sections

    private var employeesSection: some View {
        Section {
            ForEach(viewModel.employees) { employee in
                EmployeeBreakdownRow(employee: employee)
            }
        } header: {
            Text("Employees")
        } footer: {
            Text("Created \(viewModel.formattedCreatedDate)")
        }
    }

    private var summarySection: some View {
        Section {
            SummaryCard(title: "Payroll Summary", rows: summaryRows)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
        }
    }

    // MARK: - Summary Rows

    /// Summary rows for the card; Total Taxes is omitted when zero.
    private var summaryRows: [SummaryRow] {
        var rows = [SummaryRow(title: "Total Wages", value: viewModel.formattedTotalWages)]
        if viewModel.shouldShowTotalTaxes {
            rows.append(SummaryRow(title: "Total Taxes", value: viewModel.formattedTotalTaxes))
        }
        rows.append(SummaryRow(title: "Total Net", value: viewModel.formattedTotalNet, isProminent: true))
        return rows
    }
}

// MARK: - Preview

#Preview("Payroll Detail") {
    NavigationStack {
        PayrollDetailView(viewModel: PayrollDetailViewModel(payroll: .sample))
    }
}
