//
//  DogBreed.swift
//  TheBreedExplorer
//

import Foundation

nonisolated struct DogBreed: Identifiable, Hashable, Sendable {
    /// API keyword, stable across refreshes: `"pug"`, `"bulldog/french"`.
    let id: String
    /// Display name: `"Pug"`, `"Bulldog French"`.
    let name: String
}
