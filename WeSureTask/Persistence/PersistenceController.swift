//
//  PersistenceController.swift
//  WeSureTask
//

import CoreData
import OSLog

/// Owns the Core Data stack for the app.
///
/// This is the only singleton in the project (`shared`) — everything else is
/// constructor-injected. An `inMemory` variant backs unit tests and SwiftUI
/// previews so they never touch the on-disk store.
final class PersistenceController {

    // MARK: - Shared Instance

    /// The production, on-disk stack used by the running app.
    static let shared = PersistenceController()

    // MARK: - Properties

    /// The underlying persistent container.
    let container: NSPersistentContainer

    /// Convenience accessor for the main-queue context.
    var viewContext: NSManagedObjectContext {
        container.viewContext
    }

    private static let logger = Logger(subsystem: "com.WeSureTask", category: "Persistence")

    /// The managed object model, loaded once and shared between the on-disk
    /// and in-memory stacks (loading it twice would register duplicate
    /// entity descriptions and trigger runtime warnings in tests).
    private static let model: NSManagedObjectModel = {
        guard
            let url = Bundle(for: PersistenceController.self)
                .url(forResource: "PayrollModel", withExtension: "momd"),
            let model = NSManagedObjectModel(contentsOf: url)
        else {
            logger.fault("Unable to locate PayrollModel.momd in the app bundle.")
            return NSManagedObjectModel()
        }
        return model
    }()

    // MARK: - Init

    /// Creates the stack.
    /// - Parameter inMemory: When `true`, the store is written to `/dev/null`
    ///   so nothing persists between runs (tests and previews).
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "PayrollModel", managedObjectModel: Self.model)

        if inMemory, let description = container.persistentStoreDescriptions.first {
            description.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error {
                // Deliberately not fatal: the app degrades to an empty state
                // and surfaces failures through AppError on the next fetch.
                Self.logger.error("Failed to load persistent store: \(error.localizedDescription)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
}
