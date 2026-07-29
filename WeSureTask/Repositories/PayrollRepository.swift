//
//  PayrollRepository.swift
//  WeSureTask
//

import Foundation
import OSLog

/// Offline-first repository coordinating the mock API and Core Data.
///
/// Strategy:
/// - **Core Data is the source of truth.** Reads always return local data.
/// - **Fetch** additionally performs a two-way sync: remote-only payrolls are
///   cached locally, local-only payrolls are pushed to the remote service.
/// - **Save/Delete** commit locally first, then push to the remote service on
///   a best-effort basis — a network failure never loses the user's data.
///
/// Both dependencies are injected as protocols, so the repository is fully
/// unit-testable with fakes.
final class PayrollRepository: PayrollRepositoryProtocol {

    // MARK: - Dependencies

    private let networkService: NetworkServiceProtocol
    private let localStore: PayrollLocalStoreProtocol
    private let logger = Logger(subsystem: "com.WeSureTask", category: "Repository")

    // MARK: - Init

    /// - Parameters:
    ///   - networkService: The (mock) remote API client.
    ///   - localStore: The Core Data-backed local cache.
    init(networkService: NetworkServiceProtocol, localStore: PayrollLocalStoreProtocol) {
        self.networkService = networkService
        self.localStore = localStore
    }

    // MARK: - PayrollRepositoryProtocol

    func fetchPayrolls() async throws -> [Payroll] {
        let local = try localStore.fetchPayrolls()
        do {
            let remote = try await networkService.fetchPayrolls()
            try cacheRemoteOnlyPayrolls(remote, existingLocal: local)
            await pushLocalOnlyPayrolls(local, existingRemote: remote)
            return try localStore.fetchPayrolls()
        } catch {
            // Offline or server error: local cache keeps the app fully usable.
            logger.warning("Remote fetch failed, serving local cache: \(error.localizedDescription)")
            return local
        }
    }

    func savePayroll(_ payroll: Payroll) async throws {
        try localStore.save(payroll)
        await pushToRemote { try await self.networkService.savePayroll(payroll) }
    }

    func deletePayroll(id: UUID) async throws {
        try localStore.deletePayroll(id: id)
        await pushToRemote { try await self.networkService.deletePayroll(id: id) }
    }

    // MARK: - Sync Helpers

    /// Stores payrolls that exist remotely but not locally.
    private func cacheRemoteOnlyPayrolls(_ remote: [Payroll], existingLocal: [Payroll]) throws {
        let localIDs = Set(existingLocal.map(\.id))
        for payroll in remote where !localIDs.contains(payroll.id) {
            try localStore.save(payroll)
        }
    }

    /// Uploads payrolls that exist locally but not remotely (best effort).
    private func pushLocalOnlyPayrolls(_ local: [Payroll], existingRemote: [Payroll]) async {
        let remoteIDs = Set(existingRemote.map(\.id))
        for payroll in local where !remoteIDs.contains(payroll.id) {
            await pushToRemote { try await self.networkService.savePayroll(payroll) }
        }
    }

    /// Runs a remote mutation without letting its failure surface to the UI —
    /// local persistence already succeeded, so the operation is complete from
    /// the user's point of view.
    private func pushToRemote(_ operation: () async throws -> Void) async {
        do {
            try await operation()
        } catch {
            logger.warning("Remote sync failed (will retry on next fetch): \(error.localizedDescription)")
        }
    }
}
