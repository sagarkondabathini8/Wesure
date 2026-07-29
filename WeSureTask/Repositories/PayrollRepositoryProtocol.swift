//
//  PayrollRepositoryProtocol.swift
//  WeSureTask
//

import Foundation

/// The single data-access boundary the UI layer talks to.
///
/// View models depend on this protocol only — they never know whether a
/// payroll came from the network or from Core Data, which keeps them trivial
/// to unit test with an in-memory fake.
protocol PayrollRepositoryProtocol {

    /// Loads every payroll, newest first, syncing the remote service and the
    /// local store along the way.
    func fetchPayrolls() async throws -> [Payroll]

    /// Persists a new payroll locally and pushes it to the remote service.
    func savePayroll(_ payroll: Payroll) async throws

    /// Deletes a payroll locally and from the remote service.
    func deletePayroll(id: UUID) async throws
}
