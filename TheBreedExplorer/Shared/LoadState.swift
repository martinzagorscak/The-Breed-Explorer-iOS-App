//
//  LoadState.swift
//  TheBreedExplorer
//

import Foundation

/// UI state of a screen that loads data asynchronously
enum LoadState<Value> {
    case loading
    case loaded(Value)
    case empty
    case error(message: String)
}

extension LoadState: Equatable where Value: Equatable {}
