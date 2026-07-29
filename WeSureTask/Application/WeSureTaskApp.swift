//
//  WeSureTaskApp.swift
//  WeSureTask
//

import SwiftUI

/// App entry point.
///
/// Owns the composition root (``AppDependencyContainer``) and injects it into
/// the view hierarchy — the only place in the app where the production object
/// graph is assembled.
@main
struct WeSureTaskApp: App {

    // MARK: - Dependencies

    @StateObject private var container = AppDependencyContainer()

    // MARK: - Scene

    var body: some Scene {
        WindowGroup {
            PayrollListView(container: container)
                .environmentObject(container)
        }
    }
}
