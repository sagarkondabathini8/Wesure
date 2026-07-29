//
//  EmployeeEntity.swift
//  WeSureTask
//

import CoreData

/// Core Data representation of an ``Employee``.
///
/// `sortIndex` preserves the order in which employees were entered on the
/// Create Payroll screen (Core Data to-many relationships are unordered).
@objc(EmployeeEntity)
final class EmployeeEntity: NSManagedObject {

    // MARK: - Attributes

    @NSManaged var id: UUID?
    @NSManaged var name: String?
    @NSManaged var wages: Double
    @NSManaged var isExempt: Bool
    @NSManaged var sortIndex: Int16

    // MARK: - Relationships

    /// Many-to-one: the payroll this employee belongs to.
    @NSManaged var payroll: PayrollEntity?
}

// MARK: - Fetch Request

extension EmployeeEntity {

    /// Typed fetch request for this entity.
    @nonobjc static func fetchRequest() -> NSFetchRequest<EmployeeEntity> {
        NSFetchRequest<EmployeeEntity>(entityName: "EmployeeEntity")
    }
}
