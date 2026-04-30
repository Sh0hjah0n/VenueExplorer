//
//  VenueListViewModel.swift
//  VenueExplorer
//
//  Owns the state of the venue list screen: loading, filtering and the
//  visible items. The view talks to it through a delegate so the
//  view-model itself stays free of UIKit.
//

import Foundation

protocol VenueListViewModelDelegate: AnyObject {
    func venueListViewModelDidUpdate(_ viewModel: VenueListViewModel)
    func venueListViewModel(_ viewModel: VenueListViewModel,
                            didChangeLoadingState state: VenueListViewModel.LoadingState)
    func venueListViewModel(_ viewModel: VenueListViewModel,
                            didFailWith message: String)
}

final class VenueListViewModel {

    enum LoadingState: Equatable {
        case idle
        case initialLoad
        case refresh
    }

    // MARK: - Public

    weak var delegate: VenueListViewModelDelegate?

    let title = "Venues"
    let searchPlaceholder = "Search venues by name"

    private(set) var loadingState: LoadingState = .idle

    var numberOfVenues: Int { visibleVenues.count }

    // MARK: - Private state

    private let repository: VenueRepository
    private var allVenues: [Venue] = []
    private var visibleVenues: [Venue] = []
    private var searchQuery: String = ""
    private var hasLoadedSuccessfully = false

    // MARK: - Init

    init(repository: VenueRepository) {
        self.repository = repository
    }

    // MARK: - Data access

    func venue(at index: Int) -> Venue {
        visibleVenues[index]
    }

    func emptyStateMessage() -> String? {
        guard visibleVenues.isEmpty, loadingState == .idle else { return nil }

        let trimmedQuery = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedQuery.isEmpty {
            return hasLoadedSuccessfully ? "No venues available." : nil
        }
        return "No venues matching \u{201C}\(trimmedQuery)\u{201D}"
    }

    // MARK: - Intents

    func loadVenues() {
        let nextState: LoadingState = hasLoadedSuccessfully ? .refresh : .initialLoad
        updateLoadingState(nextState)

        repository.fetchVenues { [weak self] result in
            guard let self = self else { return }
            self.updateLoadingState(.idle)

            switch result {
            case .success(let venues):
                self.hasLoadedSuccessfully = true
                self.allVenues = venues
                self.applyFilter()
                self.delegate?.venueListViewModelDidUpdate(self)
            case .failure(let error):
                self.delegate?.venueListViewModel(self, didFailWith: error.localizedDescription)
            }
        }
    }

    func updateSearchQuery(_ query: String) {
        guard query != searchQuery else { return }
        searchQuery = query
        applyFilter()
        delegate?.venueListViewModelDidUpdate(self)
    }

    // MARK: - Helpers

    private func applyFilter() {
        let trimmed = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            visibleVenues = allVenues
            return
        }
        visibleVenues = allVenues.filter {
            $0.name.localizedCaseInsensitiveContains(trimmed)
        }
    }

    private func updateLoadingState(_ newState: LoadingState) {
        guard loadingState != newState else { return }
        loadingState = newState
        delegate?.venueListViewModel(self, didChangeLoadingState: newState)
    }
}
