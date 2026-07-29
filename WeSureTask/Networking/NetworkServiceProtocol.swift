//
//  NetworkServiceProtocol.swift
//  WeSureTask
//

import Foundation

/// Abstraction over the remote payroll API.
///
/// There is no real backend — ``MockNetworkService`` simulates one — but the
/// repository only ever talks to this protocol, so a real HTTP client could
/// be dropped in later without touching any other layer.
protocol NetworkServiceProtocol {

    /// Fetches every payroll known to the remote service.
    func fetchPayrolls() async throws -> [Payroll]

    /// Uploads a payroll to the remote service.
    func savePayroll(_ payroll: Payroll) async throws

    /// Deletes the payroll with the given identifier from the remote service.
    func deletePayroll(id: UUID) async throws
}
