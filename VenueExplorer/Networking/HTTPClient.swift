//
//  HTTPClient.swift
//  VenueExplorer
//
//  Lightweight abstraction over `URLSession` so that the rest of the
//  app depends on a protocol instead of a concrete networking stack.
//  This makes the code straightforward to test with a stub client.
//

import Foundation

protocol HTTPClient: AnyObject {
    func data(from url: URL,
              completion: @escaping (Result<Data, NetworkError>) -> Void)
}

final class URLSessionHTTPClient: HTTPClient {

    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func data(from url: URL,
              completion: @escaping (Result<Data, NetworkError>) -> Void) {
        let task = session.dataTask(with: url) { data, _, error in
            if let error = error {
                completion(.failure(.transport(error)))
                return
            }
            guard let data = data else {
                completion(.failure(.noData))
                return
            }
            completion(.success(data))
        }
        task.resume()
    }
}
