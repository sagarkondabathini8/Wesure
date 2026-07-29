//
//  AppDependencyContainer.swift
//  WeSureTask
//

import Combine
import Foundation

/// Composition root: the one place where concrete types are wired together.
///
/// Everything downstream receives protocols through constructor injection —
/// no view model ever instantiates its own dependencies. The container also
/// acts as a view-model factory so views can create children without knowing
/// how they are assembled.
class AppDependencyContainer: ObservableObject {

    // MARK: - Dependencies

    /// The app-wide payroll repository.
    let repository: PayrollRepositoryProtocol

    // MARK: - Init

    /// Designated initializer — used directly by tests and previews.
    init(repository: PayrollRepositoryProtocol) {
        self.repository = repository
    }

    /// Production wiring: on-disk Core Data + simulated network.
    convenience init() {
        let localStore = CoreDataManager(context: PersistenceController.shared.viewContext)
        let networkService = MockNetworkService()
        self.init(repository: PayrollRepository(networkService: networkService, localStore: localStore))
    }

    // MARK: - View Model Factories

    /// Builds the view model backing the payroll list screen.
    func makePayrollListViewModel() -> PayrollListViewModel {
        PayrollListViewModel(repository: repository)
    }

    /// Builds the view model backing the create payroll screen.
    func makeCreatePayrollViewModel() -> CreatePayrollViewModel {
        CreatePayrollViewModel(repository: repository)
    }

    /// Builds the view model backing the payroll detail screen.
    func makePayrollDetailViewModel(for payroll: Payroll) -> PayrollDetailViewModel {
        PayrollDetailViewModel(payroll: payroll)
    }
}

// MARK: - Preview Support

#if DEBUG
extension AppDependencyContainer {

    /// A fully wired container backed by an **in-memory** store, pre-seeded
    /// with sample data for SwiftUI previews.
    static let preview: AppDependencyContainer = {
        let persistence = PersistenceController(inMemory: true)
        let localStore = CoreDataManager(context: persistence.viewContext)
        for payroll in Payroll.sampleList {
            try? localStore.save(payroll)
        }
        let networkService = MockNetworkService(latency: .zero)
        let repository = PayrollRepository(networkService: networkService, localStore: localStore)
        return AppDependencyContainer(repository: repository)
    }()
}
#endif
