//
//  TaxCalculatorTests.swift
//  WeSureTaskTests
//

import XCTest
@testable import WeSureTask

/// Exercises the tax policy in ``TaxCalculator``, with a focus on the
/// boundary around the 1,000 threshold and the exemption flag.
final class TaxCalculatorTests: XCTestCase {

    private let accuracy = 0.000_001

    // MARK: - Threshold Boundary

    /// Wages of exactly 1,000 are NOT taxable — the rule is strictly
    /// greater than the threshold.
    func testExactlyOneThousandWageIsNotTaxed() {
        XCTAssertEqual(TaxCalculator.tax(forWages: 1_000, isExempt: false), 0)
        XCTAssertEqual(TaxCalculator.net(forWages: 1_000, isExempt: false), 1_000)
    }

    /// One cent over the threshold makes the full amount taxable at 5%.
    func testOneCentOverThresholdIsTaxed() {
        let tax = TaxCalculator.tax(forWages: 1_000.01, isExempt: false)
        XCTAssertEqual(tax, 50.0005, accuracy: accuracy)
        XCTAssertEqual(
            TaxCalculator.net(forWages: 1_000.01, isExempt: false),
            1_000.01 - 50.0005,
            accuracy: accuracy
        )
    }

    func testWageBelowThresholdIsNotTaxed() {
        XCTAssertEqual(TaxCalculator.tax(forWages: 999.99, isExempt: false), 0)
    }

    // MARK: - Exemption

    /// Exempt employees pay no tax regardless of wage size.
    func testExemptEmployeeAboveThresholdPaysNoTax() {
        XCTAssertEqual(TaxCalculator.tax(forWages: 50_000, isExempt: true), 0)
        XCTAssertEqual(TaxCalculator.net(forWages: 50_000, isExempt: true), 50_000)
    }

    func testExemptEmployeeBelowThresholdPaysNoTax() {
        XCTAssertEqual(TaxCalculator.tax(forWages: 500, isExempt: true), 0)
    }

    // MARK: - Standard Cases

    func testTaxableWageIsTaxedAtFivePercent() {
        XCTAssertEqual(TaxCalculator.tax(forWages: 2_000, isExempt: false), 100, accuracy: accuracy)
        XCTAssertEqual(TaxCalculator.net(forWages: 2_000, isExempt: false), 1_900, accuracy: accuracy)
    }

    func testZeroWageProducesZeroTaxAndNet() {
        XCTAssertEqual(TaxCalculator.tax(forWages: 0, isExempt: false), 0)
        XCTAssertEqual(TaxCalculator.net(forWages: 0, isExempt: false), 0)
    }

    // MARK: - Aggregations

    func testAggregationsOverEmptyEmployeeListAreZero() {
        XCTAssertEqual(TaxCalculator.totalWages(for: []), 0)
        XCTAssertEqual(TaxCalculator.totalTaxes(for: []), 0)
        XCTAssertEqual(TaxCalculator.totalNet(for: []), 0)
    }

    func testAggregationsSumAcrossMixedEmployees() {
        let employees = [
            Employee(name: "Taxable", wages: 2_000, isExempt: false),   // tax 100
            Employee(name: "Exempt", wages: 3_000, isExempt: true),     // tax 0
            Employee(name: "Threshold", wages: 1_000, isExempt: false)  // tax 0
        ]
        XCTAssertEqual(TaxCalculator.totalWages(for: employees), 6_000, accuracy: accuracy)
        XCTAssertEqual(TaxCalculator.totalTaxes(for: employees), 100, accuracy: accuracy)
        XCTAssertEqual(TaxCalculator.totalNet(for: employees), 5_900, accuracy: accuracy)
    }
}
