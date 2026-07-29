//
//  PayrollEntity.swift
//  WeSureTask
//

import CoreData

/// Core Data representation of a ``Payroll``.
///
/// Manual `NSManagedObject` subclass (codegen is disabled in the model) so the
/// persistence schema is explicit and versionable in source control.
@objc(PayrollEntity)
final class PayrollEntity: NSManagedObject {

    // MARK: - Attributes

    @NSManaged var id: UUID?
    @NSManaged var createdDate: Date?

    // MARK: - Relationships

    /// One-to-many: a payroll owns its employees (cascade delete).
    @NSManaged var employees: NSSet?
}

// MARK: - Fetch Request

extension PayrollEntity {

    /// Typed fetch request for this entity.
    @nonobjc static func fetchRequest() -> NSFetchRequest<PayrollEntity> {
        NSFetchRequest<PayrollEntity>(entityName: "PayrollEntity")
    }
}
