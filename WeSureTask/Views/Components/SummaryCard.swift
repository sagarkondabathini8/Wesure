//
//  SummaryCard.swift
//  WeSureTask
//

import SwiftUI

/// A single labeled row inside a ``SummaryCard``.
struct SummaryRow: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    /// Prominent rows (e.g. Total Net) render larger and tinted.
    var isProminent = false
}

/// Rounded card listing label/value rows — used for the payroll summary on
/// the detail screen and reusable anywhere totals need to be shown.
struct SummaryCard: View {

    // MARK: - Configuration

    let title: String
    let rows: [SummaryRow]

    // MARK: - Body

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Label(title, systemImage: "chart.pie.fill")
                .font(.headline)
                .foregroundStyle(.secondary)

            ForEach(rows) { row in
                rowView(for: row)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    // MARK: - Subviews

    @ViewBuilder
    private func rowView(for row: SummaryRow) -> some View {
        HStack {
            Text(row.title)
                .font(row.isProminent ? .headline : .subheadline)
                .foregroundStyle(row.isProminent ? .primary : .secondary)
            Spacer()
            Text(row.value)
                .font(row.isProminent ? .title3.bold() : .subheadline.weight(.medium))
                .foregroundStyle(row.isProminent ? Color.accentColor : .primary)
                .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(row.title): \(row.value)")
    }
}

// MARK: - Preview

#Preview("Summary Card") {
    SummaryCard(
        title: "Payroll Summary",
        rows: [
            SummaryRow(title: "Total Wages", value: "$7,330.50"),
            SummaryRow(title: "Total Taxes", value: "$170.00"),
            SummaryRow(title: "Total Net", value: "$7,160.50", isProminent: true)
        ]
    )
    .padding()
}
