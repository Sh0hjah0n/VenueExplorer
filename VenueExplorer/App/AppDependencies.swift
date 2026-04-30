//
//  AppDependencies.swift
//  VenueExplorer
//
//  Composition root: builds the dependency graph and acts as a factory
//  for the screens of the app. Keeping the wiring here means individual
//  view controllers don't need to know how their dependencies are made.
//

import UIKit

final class AppDependencies {

    // MARK: - API

    private enum API {
        static let venuesEndpoint = URL(
            string: "https://mocki.io/v1/fd8cd49d-db28-4606-96bd-ba73d6d5bca9"
        )!
    }

    // MARK: - Shared services

    private lazy var httpClient: HTTPClient = URLSessionHTTPClient()

    private lazy var venueRepository: VenueRepository = RemoteVenueRepository(
        client: httpClient,
        endpoint: API.venuesEndpoint
    )

    private lazy var imageLoader: ImageLoader = RemoteImageLoader()

    // MARK: - Screen factories

    func makeVenueListViewController(onSelectVenue: @escaping (Venue) -> Void) -> VenueListViewController {
        let viewModel = VenueListViewModel(repository: venueRepository)
        return VenueListViewController(
            viewModel: viewModel,
            imageLoader: imageLoader,
            onSelectVenue: onSelectVenue
        )
    }

    func makeVenueDetailViewController(for venue: Venue) -> VenueDetailViewController {
        let viewModel = VenueDetailViewModel(venue: venue, imageLoader: imageLoader)
        return VenueDetailViewController(viewModel: viewModel)
    }
}
