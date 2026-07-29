//
//  TestDoubles.swift
//  WeSureTaskTests
//

import Foundation
@testable import WeSureTask

// MARK: - Failing Network Service

/// A network service whose every call fails — used to verify the
/// repository's offline fallback behavior.
final class FailingNetworkService: NetworkServiceProtocol {

    private(set) var fetchCallCount = 0

    func fetchPayrolls() async throws -> [Payroll] {
        fetchCallCount += 1
        throw AppError.networkFailure
    }

    func savePayroll(_ payroll: Payroll) async throws {
        throw AppError.networkFailure
    }

    func deletePayroll(id: UUID) async throws {
        throw AppError.networkFailure
    }
}

// MARK: - Network Spy

/// Records every call made to it while behaving like a working remote store —
/// used to assert the repository keeps the mock API in sync.
final class NetworkServiceSpy: NetworkServiceProtocol {

    private(set) var savedPayrolls: [Payroll] = []
    private(set) var deletedIDs: [UUID] = []
    var stubbedRemotePayrolls: [Payroll] = []

    func fetchPayrolls() async throws -> [Payroll] {
        stubbedRemotePayrolls
    }

    func savePayroll(_ payroll: Payroll) async throws {
        savedPayrolls.append(payroll)
    }

    func deletePayroll(id: UUID) async throws {
        deletedIDs.append(id)
    }
}
