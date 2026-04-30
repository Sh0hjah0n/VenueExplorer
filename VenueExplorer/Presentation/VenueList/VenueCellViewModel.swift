//
//  VenueCellViewModel.swift
//  VenueExplorer
//
//  Per-cell view model that exposes the bits of presentation a cell
//  cares about and encapsulates the (cancellable) image download.
//

import UIKit

final class VenueCellViewModel {

    let title: String
    let subtitle: String
    let imageURL: URL?

    private let imageLoader: ImageLoader
    private var imageRequest: Cancellable?

    init(venue: Venue, imageLoader: ImageLoader) {
        self.title = venue.name
        self.subtitle = venue.shortDescription
        self.imageURL = venue.imageURL
        self.imageLoader = imageLoader
    }

    func loadImage(completion: @escaping (UIImage?) -> Void) {
        guard let url = imageURL else {
            completion(nil)
            return
        }
        imageRequest = imageLoader.loadImage(from: url, completion: completion)
    }

    func cancelImageLoad() {
        imageRequest?.cancel()
        imageRequest = nil
    }
}
