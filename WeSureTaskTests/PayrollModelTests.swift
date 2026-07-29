//
//  PayrollModelTests.swift
//  WeSureTaskTests
//

import XCTest
@testable import WeSureTask

/// Verifies the computed totals on ``Payroll`` and ``Employee``, including
/// edge cases: no employees and a very large payroll.
final class PayrollModelTests: XCTestCase {

    private let accuracy = 0.000_001

    // MARK: - Employee Computed Properties

    func testEmployeeComputedTaxAndNet() {
        let employee = Employee(name: "Amelia", wages: 1_500, isExempt: false)
        XCTAssertEqual(employee.taxes, 75, accuracy: accuracy)
        XCTAssertEqual(employee.net, 1_425, accuracy: accuracy)
    }

    func testExemptEmployeeComputedTaxIsZero() {
        let employee = Employee(name: "Sofia", wages: 9_999, isExempt: true)
        XCTAssertEqual(employee.taxes, 0)
        XCTAssertEqual(employee.net, 9_999)
    }

    // MARK: - Payroll Totals

    func testPayrollTotalsAcrossMixedEmployees() {
        let payroll = Payroll(employees: [
            Employee(name: "A", wages: 1_000, isExempt: false),  // no tax (boundary)
            Employee(name: "B", wages: 1_000.01, isExempt: false), // taxed
            Employee(name: "C", wages: 4_000, isExempt: true)    // exempt
        ])

        XCTAssertEqual(payroll.employeeCount, 3)
        XCTAssertEqual(payroll.totalWages, 6_000.01, accuracy: accuracy)
        XCTAssertEqual(payroll.totalTaxes, 50.0005, accuracy: accuracy)
        XCTAssertEqual(payroll.totalNet, 6_000.01 - 50.0005, accuracy: accuracy)
    }

    /// A payroll with no employees must report zero everywhere, not crash.
    func testEmptyPayrollHasZeroTotals() {
        let payroll = Payroll(employees: [])
        XCTAssertEqual(payroll.employeeCount, 0)
        XCTAssertEqual(payroll.totalWages, 0)
        XCTAssertEqual(payroll.totalTaxes, 0)
        XCTAssertEqual(payroll.totalNet, 0)
    }

    /// Large payroll: 10,000 taxable employees — totals must stay exact.
    func testLargePayrollTotals() {
        let employees = (0..<10_000).map { index in
            Employee(name: "Employee \(index)", wages: 2_000, isExempt: false)
        }
        let payroll = Payroll(employees: employees)

        XCTAssertEqual(payroll.employeeCount, 10_000)
        XCTAssertEqual(payroll.totalWages, 20_000_000, accuracy: 0.01)
        XCTAssertEqual(payroll.totalTaxes, 1_000_000, accuracy: 0.01)
        XCTAssertEqual(payroll.totalNet, 19_000_000, accuracy: 0.01)
    }

    // MARK: - Codable

    /// Payrolls round-trip through JSON without losing data.
    func testPayrollCodableRoundTrip() throws {
        let original = Payroll(employees: [
            Employee(name: "Amelia", wages: 1_250.75, isExempt: false),
            Employee(name: "Noah", wages: 800, isExempt: true)
        ])

        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Payroll.self, from: data)

        XCTAssertEqual(decoded, original)
    }
}
