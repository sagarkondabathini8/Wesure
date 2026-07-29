//
//  PayrollRepositoryTests.swift
//  WeSureTaskTests
//

import XCTest
@testable import WeSureTask

/// Integration-style tests for ``PayrollRepository`` running against a real
/// ``CoreDataManager`` backed by an **in-memory** store, combined with
/// network test doubles.
final class PayrollRepositoryTests: XCTestCase {

    private var localStore: CoreDataManager!

    override func setUp() {
        super.setUp()
        // Fresh in-memory stack per test: fully isolated, nothing persists.
        let persistence = PersistenceController(inMemory: true)
        localStore = CoreDataManager(context: persistence.viewContext)
    }

    override func tearDown() {
        localStore = nil
        super.tearDown()
    }

    // MARK: - Save & Fetch

    /// Saved payrolls come back from a fetch, newest first, with employees
    /// in their original entry order.
    func testSaveThenFetchRoundTrip() async throws {
        let repository = makeRepository()
        let payroll = Payroll(employees: [
            Employee(name: "Amelia", wages: 2_400, isExempt: false),
            Employee(name: "Noah", wages: 900, isExempt: true)
        ])

        try await repository.savePayroll(payroll)
        let fetched = try await repository.fetchPayrolls()

        XCTAssertEqual(fetched, [payroll])
        XCTAssertEqual(fetched.first?.employees.map(\.name), ["Amelia", "Noah"])
    }

    /// Save pushes the payroll to the (mock) remote service as well.
    func testSaveSyncsToRemote() async throws {
        let spy = NetworkServiceSpy()
        let repository = PayrollRepository(networkService: spy, localStore: localStore)
        let payroll = Payroll(employees: [Employee(name: "Maya", wages: 1_200, isExempt: false)])

        try await repository.savePayroll(payroll)

        XCTAssertEqual(spy.savedPayrolls, [payroll])
    }

    // MARK: - Delete

    func testDeleteRemovesLocallyAndRemotely() async throws {
        let spy = NetworkServiceSpy()
        let repository = PayrollRepository(networkService: spy, localStore: localStore)
        let payroll = Payroll(employees: [Employee(name: "Ethan", wages: 700, isExempt: false)])

        try await repository.savePayroll(payroll)
        try await repository.deletePayroll(id: payroll.id)

        let fetched = try await repository.fetchPayrolls()
        XCTAssertTrue(fetched.isEmpty)
        XCTAssertEqual(spy.deletedIDs, [payroll.id])
    }

    // MARK: - Offline Behavior

    /// When the network is down, fetch still serves the local cache and
    /// never throws — the app remains fully usable offline.
    func testFetchFallsBackToLocalCacheWhenNetworkFails() async throws {
        let payroll = Payroll(employees: [Employee(name: "Olivia", wages: 3_000, isExempt: false)])
        try localStore.save(payroll)
        let repository = PayrollRepository(
            networkService: FailingNetworkService(),
            localStore: localStore
        )

        let fetched = try await repository.fetchPayrolls()

        XCTAssertEqual(fetched, [payroll])
    }

    /// A save must still succeed locally even when the remote push fails.
    func testSaveSucceedsLocallyWhenNetworkFails() async throws {
        let repository = PayrollRepository(
            networkService: FailingNetworkService(),
            localStore: localStore
        )
        let payroll = Payroll(employees: [Employee(name: "Liam", wages: 1_500, isExempt: false)])

        try await repository.savePayroll(payroll)

        let fetched = try await repository.fetchPayrolls()
        XCTAssertEqual(fetched, [payroll])
    }

    // MARK: - Two-Way Sync

    /// Payrolls that exist only on the remote get cached into Core Data.
    func testFetchCachesRemoteOnlyPayrollsLocally() async throws {
        let remotePayroll = Payroll(employees: [Employee(name: "Remote", wages: 2_000, isExempt: false)])
        let spy = NetworkServiceSpy()
        spy.stubbedRemotePayrolls = [remotePayroll]
        let repository = PayrollRepository(networkService: spy, localStore: localStore)

        let fetched = try await repository.fetchPayrolls()

        XCTAssertEqual(fetched, [remotePayroll])
        XCTAssertEqual(try localStore.fetchPayrolls(), [remotePayroll])
    }

    /// Payrolls that exist only locally get pushed up to the remote.
    func testFetchPushesLocalOnlyPayrollsToRemote() async throws {
        let localPayroll = Payroll(employees: [Employee(name: "Local", wages: 800, isExempt: true)])
        try localStore.save(localPayroll)
        let spy = NetworkServiceSpy()
        let repository = PayrollRepository(networkService: spy, localStore: localStore)

        _ = try await repository.fetchPayrolls()

        XCTAssertEqual(spy.savedPayrolls, [localPayroll])
    }

    /// End-to-end with the real ``MockNetworkService`` at zero latency.
    func testEndToEndWithMockNetworkService() async throws {
        let repository = PayrollRepository(
            networkService: MockNetworkService(latency: .zero),
            localStore: localStore
        )
        let payroll = Payroll(employees: [Employee(name: "Amelia", wages: 1_000.01, isExempt: false)])

        try await repository.savePayroll(payroll)
        let fetched = try await repository.fetchPayrolls()

        XCTAssertEqual(fetched, [payroll])
        XCTAssertEqual(fetched.first?.totalTaxes ?? 0, 50.0005, accuracy: 0.000_001)
    }

    // MARK: - Helpers

    private func makeRepository() -> PayrollRepository {
        PayrollRepository(
            networkService: MockNetworkService(latency: .zero),
            localStore: localStore
        )
    }
}
