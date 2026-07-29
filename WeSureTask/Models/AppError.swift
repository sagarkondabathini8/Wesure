//
//  AppError.swift
//  WeSureTask
//

import Foundation

/// Unified, user-presentable error type for the whole app.
///
/// Every layer (network, persistence, repository) maps its failures into an
/// `AppError` so the UI can show a single, friendly alert and recover
/// gracefully instead of crashing.
enum AppError: LocalizedError, Identifiable, Equatable {

    /// The (mock) network request failed.
    case networkFailure

    /// Reading from or writing to the local Core Data store failed.
    case persistenceFailure(reason: String)

    /// The user supplied invalid input (empty name, non-positive wage, …).
    case invalidInput

    /// Anything unexpected.
    case unknown

    // MARK: - Identifiable

    var id: String { localizedDescription }

    // MARK: - LocalizedError

    var errorDescription: String? {
        switch self {
        case .networkFailure:
            return "We couldn't reach the payroll service. Please try again."
        case .persistenceFailure(let reason):
            return "Something went wrong while saving your data. \(reason)"
        case .invalidInput:
            return "Please review the highlighted fields and try again."
        case .unknown:
            return "An unexpected error occurred. Please try again."
        }
    }
}
