//
//  VenueListViewController.swift
//  VenueExplorer
//
//  Created by Shohjaxon Maxmudov on 28/04/26.
//

import UIKit

final class VenueListViewController: UIViewController {

    // MARK: - UI Elements
    private let tableView = UITableView()
    private let searchController = UISearchController(searchResultsController: nil)
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let emptyStateLabel = UILabel()
    private let refreshControl = UIRefreshControl()

    // MARK: - Data
    private var allVenues: [Venue] = []
    private var filteredVenues: [Venue] = []
    private var hasLoadedOnce = false

    private static let defaultEmptyStateText = "No venues found"

    private var isSearching: Bool {
        return searchController.isActive && !(searchController.searchBar.text?.isEmpty ?? true)
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupConstraints()
        setupSearch()
        setupRefreshControl()
        fetchVenues()
    }

    // MARK: - Setup UI
    private func setupViews() {
        view.backgroundColor = .systemBackground
        title = "Venues"

        tableView.register(VenueCell.self, forCellReuseIdentifier: VenueCell.reuseIdentifier)
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 100
        tableView.backgroundColor = .systemBackground
        tableView.showsVerticalScrollIndicator = false
        view.addSubview(tableView)

        activityIndicator.hidesWhenStopped = true
        activityIndicator.color = .systemBlue
        view.addSubview(activityIndicator)

        emptyStateLabel.text = Self.defaultEmptyStateText
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.font = UIFont.systemFont(ofSize: 16)
        emptyStateLabel.textColor = .secondaryLabel
        emptyStateLabel.isHidden = true
        view.addSubview(emptyStateLabel)
    }

    private func setupConstraints() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    private func setupSearch() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search venues by name"
        searchController.searchBar.tintColor = .systemBlue
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
    }

    private func setupRefreshControl() {
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }

    // MARK: - Data Fetching
    private func fetchVenues(isRefresh: Bool = false) {
        // Only show the center spinner on the first load; pull-to-refresh has its own indicator.
        if !isRefresh && !hasLoadedOnce {
            activityIndicator.startAnimating()
        }
        emptyStateLabel.isHidden = true

        VenueService.shared.fetchVenues { [weak self] venues, error in
            guard let self = self else { return }

            // Always stop both indicators no matter how this completion exits.
            defer {
                self.activityIndicator.stopAnimating()
                if self.refreshControl.isRefreshing {
                    self.refreshControl.endRefreshing()
                }
            }

            if let error = error {
                self.showError(message: error.localizedDescription)
                return
            }

            guard let venues = venues, !venues.isEmpty else {
                self.allVenues = []
                self.filteredVenues = []
                self.tableView.reloadData()
                self.showEmptyState(text: Self.defaultEmptyStateText)
                return
            }

            self.hasLoadedOnce = true
            self.allVenues = venues
            self.filteredVenues = venues
            self.hideEmptyState()
            self.tableView.reloadData()
        }
    }

    @objc private func refreshData() {
        fetchVenues(isRefresh: true)
    }

    // MARK: - Error & Empty State
    private func showError(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.fetchVenues()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }

    private func showEmptyState(text: String) {
        emptyStateLabel.text = text
        emptyStateLabel.isHidden = false
    }

    private func hideEmptyState() {
        emptyStateLabel.text = Self.defaultEmptyStateText
        emptyStateLabel.isHidden = true
    }

    // MARK: - Filtering
    private func filterVenues(with query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmed.isEmpty else {
            filteredVenues = allVenues
            tableView.reloadData()
            if allVenues.isEmpty {
                showEmptyState(text: Self.defaultEmptyStateText)
            } else {
                hideEmptyState()
            }
            return
        }

        filteredVenues = allVenues.filter {
            $0.name.localizedCaseInsensitiveContains(trimmed)
        }
        tableView.reloadData()

        if filteredVenues.isEmpty {
            showEmptyState(text: "No venues matching \"\(trimmed)\"")
        } else {
            hideEmptyState()
        }
    }

    private func currentVenues() -> [Venue] {
        return isSearching ? filteredVenues : allVenues
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate
extension VenueListViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return currentVenues().count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: VenueCell.reuseIdentifier, for: indexPath) as? VenueCell else {
            return UITableViewCell()
        }
        let venue = currentVenues()[indexPath.row]
        cell.configure(with: venue)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let venue = currentVenues()[indexPath.row]
        let detailVC = VenueDetailViewController()
        detailVC.venue = venue
        navigationController?.pushViewController(detailVC, animated: true)
    }
}

// MARK: - UISearchResultsUpdating
extension VenueListViewController: UISearchResultsUpdating {

    func updateSearchResults(for searchController: UISearchController) {
        let query = searchController.searchBar.text ?? ""
        filterVenues(with: query)
    }
}
