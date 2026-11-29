//
//  LoadingView.swift
//  TheBreedExplorer
//

import SwiftUI

/// Large centered spinner (Android: `LoadingIndicator`).
struct LoadingView: View {
    var body: some View {
        ProgressView()
            .controlSize(.extraLarge)
            .tint(.accentColor)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    LoadingView()
}
