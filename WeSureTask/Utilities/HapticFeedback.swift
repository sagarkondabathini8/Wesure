//
//  HapticFeedback.swift
//  WeSureTask
//

import UIKit

/// Thin wrapper around UIKit's feedback generators.
///
/// Centralizing haptics keeps views declarative and makes the calls easy to
/// find, tweak, or disable in one place.
enum HapticFeedback {

    // MARK: - Notifications

    /// Played after a successful action (e.g. payroll saved).
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    /// Played after a destructive action completes (e.g. payroll deleted).
    static func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }

    /// Played when an action fails.
    static func error() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }

    // MARK: - Impacts

    /// Light tap for small interactions (adding/removing an employee card).
    static func lightImpact() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
}
