//
//  VenueService.swift
//  VenueExplorer
//
//  Created by Shohjaxon Maxmudov on 28/04/26.
//

import Foundation
import UIKit

final class VenueService {

    static let shared = VenueService()

    private let venuesURLString = "https://mocki.io/v1/fd8cd49d-db28-4606-96bd-ba73d6d5bca9"
    private let imageCache = NSCache<NSString, UIImage>()

    private init() {}

    // MARK: - Venues API
    func fetchVenues(completion: @escaping ([Venue]?, Error?) -> Void) {
        guard let url = URL(string: venuesURLString) else {
            let error = NSError(
                domain: "VenueService",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Invalid URL"]
            )
            DispatchQueue.main.async { completion(nil, error) }
            return
        }

        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error = error {
                DispatchQueue.main.async { completion(nil, error) }
                return
            }

            guard let data = data else {
                let error = NSError(
                    domain: "VenueService",
                    code: -2,
                    userInfo: [NSLocalizedDescriptionKey: "No data received"]
                )
                DispatchQueue.main.async { completion(nil, error) }
                return
            }

            do {
                let venues = try JSONDecoder().decode([Venue].self, from: data)
                DispatchQueue.main.async { completion(venues, nil) }
            } catch {
                DispatchQueue.main.async { completion(nil, error) }
            }
        }.resume()
    }

    // MARK: - Image Loading & Caching
    func loadImage(from urlString: String, completion: @escaping (UIImage?) -> Void) {
        let cacheKey = NSString(string: urlString)

        if let cachedImage = imageCache.object(forKey: cacheKey) {
            completion(cachedImage)
            return
        }

        guard let url = URL(string: urlString) else {
            completion(nil)
            return
        }

        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            guard
                error == nil,
                let data = data,
                let image = UIImage(data: data)
            else {
                DispatchQueue.main.async { completion(nil) }
                return
            }

            self?.imageCache.setObject(image, forKey: cacheKey)
            DispatchQueue.main.async { completion(image) }
        }.resume()
    }
}
