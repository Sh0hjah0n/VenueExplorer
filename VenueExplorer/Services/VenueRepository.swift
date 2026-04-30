//
//  VenueRepository.swift
//  VenueExplorer
//
//  Repository abstraction for fetching venues. A protocol keeps the
//  presentation layer decoupled from the concrete networking stack
//  and makes it trivial to inject test doubles.
//

import Foundation

protocol VenueRepository: AnyObject {
    func fetchVenues(completion: @escaping (Result<[Venue], NetworkError>) -> Void)
}

final class RemoteVenueRepository: VenueRepository {

    private let client: HTTPClient
    private let endpoint: URL
    private let decoder: JSONDecoder
    private let callbackQueue: DispatchQueue

    init(client: HTTPClient,
         endpoint: URL,
         decoder: JSONDecoder = JSONDecoder(),
         callbackQueue: DispatchQueue = .main) {
        self.client = client
        self.endpoint = endpoint
        self.decoder = decoder
        self.callbackQueue = callbackQueue
    }

    func fetchVenues(completion: @escaping (Result<[Venue], NetworkError>) -> Void) {
        client.data(from: endpoint) { [decoder, callbackQueue] result in
            let mapped = result.flatMap { data -> Result<[Venue], NetworkError> in
                do {
                    let venues = try decoder.decode([Venue].self, from: data)
                    return .success(venues)
                } catch {
                    return .failure(.decoding(error))
                }
            }
            callbackQueue.async { completion(mapped) }
        }
    }
}
