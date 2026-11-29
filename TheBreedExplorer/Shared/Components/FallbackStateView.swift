//
//  FallbackStateView.swift
//  TheBreedExplorer
//

import SwiftUI

/// Centered message with an optional call to action (Android: `FallbackState`).
struct FallbackStateView: View {
    struct Action {
        let title: LocalizedStringResource
        let perform: () -> Void
    }

    private let title: Text
    private let action: Action?

    /// Title looked up in the String Catalog.
    init(title: LocalizedStringResource, action: Action? = nil) {
        self.title = Text(title)
        self.action = action
    }

    /// Title that is already localized (e.g. `DogAPIError.userMessage`).
    init(verbatim title: String, action: Action? = nil) {
        self.title = Text(verbatim: title)
        self.action = action
    }

    var body: some View {
        VStack(spacing: Spacing.s200) {
            title
                .font(.largeTitle)
                .multilineTextAlignment(.center)

            if let action {
                Button(action: action.perform) {
                    Text(action.title)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }
        }
        .padding(Spacing.s800)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview("Message") {
    FallbackStateView(title: "No dog breeds found")
}

#Preview("With action") {
    FallbackStateView(title: "Error occurred", action: .init(title: "Try again") {})
}
