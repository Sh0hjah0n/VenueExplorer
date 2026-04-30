//
//  NetworkError.swift
//  VenueExplorer
//
//  A typed error used across the networking layer so the upper layers
//  don't have to know about `NSError` / `URLError` specifics.
//

import Foundation

enum NetworkError: Error {
    case invalidURL
    case noData
    case decoding(Error)
    case transport(Error)
}

// MARK: - LocalizedError

extension NetworkError: LocalizedError {

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The request URL is invalid."
        case .noData:
            return "No data was received from the server."
        case .decoding:
            return "We couldn't read the response from the server."
        case .transport(let error):
            return error.localizedDescription
        }
    }
}
