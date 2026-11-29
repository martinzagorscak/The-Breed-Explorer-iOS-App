//
//  DogAPIError+Message.swift
//  TheBreedExplorer
//

import Foundation

extension DogAPIError {
    /// Localized text shown to the user in error states.
    var userMessage: String {
        switch self {
        case .transport(let error) where error.code == .notConnectedToInternet:
            String(localized: "No internet connection", comment: "Error state: device is offline")
        case .transport(let error) where error.code == .timedOut:
            String(localized: "The request timed out", comment: "Error state: server did not respond in time")
        default:
            String(localized: "Error occurred", comment: "Error state: generic failure")
        }
    }
}
