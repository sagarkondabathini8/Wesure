//
//  View+Extensions.swift
//  WeSureTask
//

import SwiftUI

// MARK: - Keyboard

extension View {

    /// Resigns the first responder, dismissing any visible keyboard.
    ///
    /// Used by the keyboard toolbar's **Done** button and when tapping
    /// outside of a text field.
    func dismissKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}

// MARK: - Toast

extension View {

    /// Presents a transient toast banner at the bottom of the view.
    ///
    /// The toast animates in, stays visible for two seconds, and dismisses
    /// itself by resetting the bound message to `nil`.
    func toast(message: Binding<String?>) -> some View {
        modifier(ToastModifier(message: message))
    }
}

/// Overlays a self-dismissing ``ToastView`` while `message` is non-`nil`.
private struct ToastModifier: ViewModifier {

    @Binding var message: String?

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottom) {
                if let message {
                    ToastView(message: message)
                        .padding(.bottom, 24)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .task {
                            try? await Task.sleep(for: .seconds(2))
                            self.message = nil
                        }
                }
            }
            .animation(.spring(duration: 0.35), value: message)
    }
}
