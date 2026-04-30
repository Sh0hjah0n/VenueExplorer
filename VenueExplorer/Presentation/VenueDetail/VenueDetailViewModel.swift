//
//  VenueDetailViewModel.swift
//  VenueExplorer
//
//  Drives the detail screen: exposes the venue's display data and
//  encapsulates the (cancellable) image download.
//

import UIKit

protocol VenueDetailViewModelDelegate: AnyObject {
    func venueDetailViewModel(_ viewModel: VenueDetailViewModel,
                              didChangeImageLoading isLoading: Bool)
    func venueDetailViewModel(_ viewModel: VenueDetailViewModel,
                              didLoadImage image: UIImage?)
}

final class VenueDetailViewModel {

    // MARK: - Public

    weak var delegate: VenueDetailViewModelDelegate?

    let title: String
    let description: String
    let imageURL: URL?

    // MARK: - Private

    private let imageLoader: ImageLoader
    private var imageRequest: Cancellable?

    // MARK: - Init

    init(venue: Venue, imageLoader: ImageLoader) {
        self.title = venue.name
        self.description = venue.longDescription
        self.imageURL = venue.imageURL
        self.imageLoader = imageLoader
    }

    deinit {
        imageRequest?.cancel()
    }

    // MARK: - Intents

    func loadImage() {
        guard let url = imageURL else {
            delegate?.venueDetailViewModel(self, didLoadImage: nil)
            return
        }

        delegate?.venueDetailViewModel(self, didChangeImageLoading: true)
        imageRequest = imageLoader.loadImage(from: url) { [weak self] image in
            guard let self = self else { return }
            self.delegate?.venueDetailViewModel(self, didChangeImageLoading: false)
            self.delegate?.venueDetailViewModel(self, didLoadImage: image)
        }
    }
}
