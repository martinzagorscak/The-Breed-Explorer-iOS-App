//
//  URLSessionDogAPI.swift
//  TheBreedExplorer
//

import Foundation
import OSLog

/// Production `DogAPI` backed by `URLSession`.
nonisolated struct URLSessionDogAPI: DogAPI {
    static let imageBatchSize = 20

    /// Shared session with a 5 s request timeout.
    static let defaultSession: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 5
        return URLSession(configuration: configuration)
    }()

    private let session: URLSession

    init(session: URLSession = URLSessionDogAPI.defaultSession) {
        self.session = session
    }

    func fetchAllBreeds() async throws(DogAPIError) -> APIDogBreedsResponse {
        try await get(.allBreeds)
    }
    
    func fetchImages(keyword: String) async throws(DogAPIError) -> APIDogBreedGalleryResponse {
        try await get(.breedImages(keyword: keyword, count: Self.imageBatchSize))
    }

    // MARK: - Private

    private func get<Response: Decodable & Sendable>(
        _ endpoint: Endpoint
    ) async throws(DogAPIError) -> Response {
        let url = endpoint.url
        Logger.network.debug("GET \(url.absoluteString, privacy: .public)")

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch let error as URLError where error.code == .cancelled {
            throw .cancelled
        } catch is CancellationError {
            throw .cancelled
        } catch let error as URLError {
            Logger.network.error("Transport error: \(error.localizedDescription, privacy: .public)")
            throw .transport(error)
        } catch {
            throw .transport(URLError(.unknown))
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw .invalidResponse
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            Logger.network.error("HTTP \(httpResponse.statusCode) for \(url.absoluteString, privacy: .public)")
            throw .httpStatus(httpResponse.statusCode)
        }

        do {
            return try await Self.decode(data)
        } catch {
            Logger.network.error("Decoding failed: \(error.localizedDescription, privacy: .public)")
            throw .decoding
        }
    }

    /// Decodes on the concurrent executor so large payloads never block the main actor.
    @concurrent
    private static func decode<Response: Decodable & Sendable>(_ data: Data) async throws -> Response {
        try JSONDecoder().decode(Response.self, from: data)
    }
}
