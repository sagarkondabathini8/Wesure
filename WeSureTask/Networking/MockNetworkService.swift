//
//  MockNetworkService.swift
//  WeSureTask
//

import Foundation

/// Simulated remote payroll API.
///
/// Behaves like a real service — artificial latency via `Task.sleep`, an
/// in-memory "server-side" store, and optional failure injection — while the
/// rest of the app remains completely unaware that it is a mock.
final class MockNetworkService: NetworkServiceProtocol {

    // MARK: - Configuration

    /// Artificial latency applied to every request.
    private let latency: Duration

    /// When `true`, every request throws ``AppError/networkFailure``.
    /// Useful for exercising offline/error paths in tests.
    private let simulatesFailure: Bool

    /// In-memory "server-side" database, keyed by payroll identifier.
    private var remoteStore: [UUID: Payroll] = [:]

    // MARK: - Init

    /// - Parameters:
    ///   - latency: Simulated round-trip delay (default 500 ms). Pass
    ///     `.zero` in unit tests to keep them fast.
    ///   - simulatesFailure: Forces every call to fail when `true`.
    init(latency: Duration = .milliseconds(500), simulatesFailure: Bool = false) {
        self.latency = latency
        self.simulatesFailure = simulatesFailure
    }

    // MARK: - NetworkServiceProtocol

    func fetchPayrolls() async throws -> [Payroll] {
        try await simulateRequest()
        return remoteStore.values.sorted { $0.createdDate > $1.createdDate }
    }

    func savePayroll(_ payroll: Payroll) async throws {
        try await simulateRequest()
        remoteStore[payroll.id] = payroll
    }

    func deletePayroll(id: UUID) async throws {
        try await simulateRequest()
        remoteStore.removeValue(forKey: id)
    }

    // MARK: - Private Helpers

    /// Applies the artificial latency and the optional failure injection.
    private func simulateRequest() async throws {
        try await Task.sleep(for: latency)
        if simulatesFailure {
            throw AppError.networkFailure
        }
    }
}
