//
//  RemoteImage.swift
//  TheBreedExplorer
//

import SwiftUI

/// Network image with placeholder, failure fallback and fade-in (Android: Coil `AsyncImage`).
struct RemoteImage: View {
    let url: URL

    var body: some View {
        AsyncImage(url: url, transaction: Transaction(animation: .easeInOut(duration: 0.25))) { phase in
            switch phase {
            case .success(let image):
                image
                    .resizable()
                    .scaledToFit()
                    .transition(.opacity)
            case .failure:
                illustration(.dogFallback)
            case .empty:
                illustration(.dogPlaceholder)
            @unknown default:
                illustration(.dogPlaceholder)
            }
        }
    }

    private func illustration(_ resource: ImageResource) -> some View {
        Color.clear
            .aspectRatio(1, contentMode: .fit)
            .overlay {
                Image(resource)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(.tertiary)
                    .padding(Spacing.s800)
            }
    }
}

#Preview {
    RemoteImage(url: URL(string: "https://images.dog.ceo/breeds/pug/n02110958_1975.jpg")!)
        .frame(width: 200)
}
