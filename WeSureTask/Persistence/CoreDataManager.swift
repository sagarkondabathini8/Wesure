//
//  CoreDataManager.swift
//  WeSureTask
//

import CoreData

// MARK: - Local Store Abstraction

/// Abstraction over the local persistence layer.
///
/// The repository depends on this protocol (not on Core Data directly), so
/// the storage engine can be swapped or mocked in unit tests.
protocol PayrollLocalStoreProtocol {

    /// Returns every stored payroll, newest first.
    func fetchPayrolls() throws -> [Payroll]

    /// Inserts the payroll, or replaces an existing one with the same `id`.
    func save(_ payroll: Payroll) throws

    /// Removes the payroll with the given identifier. No-op if absent.
    func deletePayroll(id: UUID) throws
}

// MARK: - Core Data Implementation

/// Core Data-backed implementation of ``PayrollLocalStoreProtocol``.
///
/// Owns all mapping between domain models (`Payroll`/`Employee`) and managed
/// objects (`PayrollEntity`/`EmployeeEntity`), keeping Core Data types from
/// leaking into the rest of the app.
final class CoreDataManager: PayrollLocalStoreProtocol {

    // MARK: - Dependencies

    private let context: NSManagedObjectContext

    /// - Parameter context: The managed object context to operate on
    ///   (the main-queue `viewContext` in production).
    init(context: NSManagedObjectContext) {
        self.context = context
    }

    // MARK: - Fetch

    func fetchPayrolls() throws -> [Payroll] {
        let request = PayrollEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdDate", ascending: false)]
        do {
            return try context.fetch(request).compactMap(Self.payroll(from:))
        } catch {
            throw AppError.persistenceFailure(reason: error.localizedDescription)
        }
    }

    // MARK: - Save

    func save(_ payroll: Payroll) throws {
        do {
            if let existing = try fetchEntity(withID: payroll.id) {
                context.delete(existing)
            }
            insertEntity(for: payroll)
            try saveContextIfNeeded()
        } catch let error as AppError {
            throw error
        } catch {
            context.rollback()
            throw AppError.persistenceFailure(reason: error.localizedDescription)
        }
    }

    // MARK: - Delete

    func deletePayroll(id: UUID) throws {
        do {
            guard let entity = try fetchEntity(withID: id) else { return }
            context.delete(entity)
            try saveContextIfNeeded()
        } catch {
            context.rollback()
            throw AppError.persistenceFailure(reason: error.localizedDescription)
        }
    }

    // MARK: - Private Helpers

    private func fetchEntity(withID id: UUID) throws -> PayrollEntity? {
        let request = PayrollEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    private func insertEntity(for payroll: Payroll) {
        let entity = PayrollEntity(context: context)
        entity.id = payroll.id
        entity.createdDate = payroll.createdDate

        for (index, employee) in payroll.employees.enumerated() {
            let employeeEntity = EmployeeEntity(context: context)
            employeeEntity.id = employee.id
            employeeEntity.name = employee.name
            employeeEntity.wages = employee.wages
            employeeEntity.isExempt = employee.isExempt
            employeeEntity.sortIndex = Int16(clamping: index)
            employeeEntity.payroll = entity
        }
    }

    private func saveContextIfNeeded() throws {
        guard context.hasChanges else { return }
        try context.save()
    }

    // MARK: - Mapping

    /// Maps a managed object graph into an immutable domain model.
    nonisolated private static func payroll(from entity: PayrollEntity) -> Payroll? {
        guard let id = entity.id, let createdDate = entity.createdDate else { return nil }

        let employees = (entity.employees?.allObjects as? [EmployeeEntity] ?? [])
            .sorted { $0.sortIndex < $1.sortIndex }
            .compactMap(employee(from:))

        return Payroll(id: id, createdDate: createdDate, employees: employees)
    }

    nonisolated private static func employee(from entity: EmployeeEntity) -> Employee? {
        guard let id = entity.id, let name = entity.name else { return nil }
        return Employee(id: id, name: name, wages: entity.wages, isExempt: entity.isExempt)
    }
}
