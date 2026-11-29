//
//  FavoriteButton.swift
//  TheBreedExplorer
//

import SwiftUI

/// Heart toggle used on breed rows and in the gallery toolbar
/// (Android: `IconButton` with `ic_favorite` / `ic_favorite_filled`).
struct FavoriteButton: View {
    let isFavorite: Bool
    var size: CGFloat = 24
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: isFavorite ? "heart.fill" : "heart")
                .font(.system(size: size))
                .foregroundStyle(Color(.favoriteTint))
                .contentTransition(.symbolEffect(.replace))
                .frame(width: 44, height: 44)
                .contentShape(.circle)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: isFavorite)
        .accessibilityLabel(isFavorite ? Text("Remove from favorites") : Text("Add to favorites"))
    }
}

#Preview {
    HStack {
        FavoriteButton(isFavorite: false) {}
        FavoriteButton(isFavorite: true) {}
    }
}
