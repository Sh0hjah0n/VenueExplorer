//
//  VenueListViewController.swift
//  VenueExplorer
//
//  Thin view layer for the venue list screen. All state and decisions
//  live in `VenueListViewModel`; this class only renders the bound
//  state and forwards user intents.
//

import UIKit

final class VenueListViewController: UIViewController {

    // MARK: - Dependencies

    private let viewModel: VenueListViewModel
    private let imageLoader: ImageLoader
    private let onSelectVenue: (Venue) -> Void

    // MARK: - Subviews

    private let tableView = UITableView()
    private let searchController = UISearchController(searchResultsController: nil)
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let emptyStateLabel = UILabel()
    private let refreshControl = UIRefreshControl()

    // MARK: - Init

    init(viewModel: VenueListViewModel,
         imageLoader: ImageLoader,
         onSelectVenue: @escaping (Venue) -> Void) {
        self.viewModel = viewModel
        self.imageLoader = imageLoader
        self.onSelectVenue = onSelectVenue
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        configureNavigationBar()
        configureSubviews()
        configureLayout()
        configureSearchController()
        configureRefreshControl()
        bindViewModel()
        viewModel.loadVenues()
    }

    // MARK: - Setup

    private func configureNavigationBar() {
        title = viewModel.title
        view.backgroundColor = .systemBackground
    }

    private func configureSubviews() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(VenueCell.self, forCellReuseIdentifier: VenueCell.reuseIdentifier)
        tableView.rowHeight = 100
        tableView.backgroundColor = .systemBackground
        tableView.showsVerticalScrollIndicator = false

        activityIndicator.hidesWhenStopped = true
        activityIndicator.color = .systemBlue

        emptyStateLabel.textAlignment = .center
        emptyStateLabel.font = .systemFont(ofSize: 16)
        emptyStateLabel.textColor = .secondaryLabel
        emptyStateLabel.numberOfLines = 0
        emptyStateLabel.isHidden = true

        [tableView, activityIndicator, emptyStateLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
    }

    private func configureLayout() {
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor),

            emptyStateLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            emptyStateLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            emptyStateLabel.leadingAnchor.constraint(
                greaterThanOrEqualTo: view.leadingAnchor,
                constant: 24
            ),
            emptyStateLabel.trailingAnchor.constraint(
                lessThanOrEqualTo: view.trailingAnchor,
                constant: -24
            )
        ])
    }

    private func configureSearchController() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = viewModel.searchPlaceholder
        searchController.searchBar.tintColor = .systemBlue
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
    }

    private func configureRefreshControl() {
        refreshControl.addTarget(self, action: #selector(handlePullToRefresh), for: .valueChanged)
        tableView.refreshControl = refreshControl
    }

    private func bindViewModel() {
        viewModel.delegate = self
    }

    // MARK: - Actions

    @objc private func handlePullToRefresh() {
        viewModel.loadVenues()
    }

    // MARK: - Rendering

    private func render() {
        tableView.reloadData()
        renderEmptyState()
    }

    private func renderEmptyState() {
        if let message = viewModel.emptyStateMessage() {
            emptyStateLabel.text = message
            emptyStateLabel.isHidden = false
        } else {
            emptyStateLabel.isHidden = true
        }
    }

    private func render(loadingState: VenueListViewModel.LoadingState) {
        switch loadingState {
        case .initialLoad:
            emptyStateLabel.isHidden = true
            activityIndicator.startAnimating()
        case .refresh:
            activityIndicator.stopAnimating()
        case .idle:
            activityIndicator.stopAnimating()
            if refreshControl.isRefreshing {
                refreshControl.endRefreshing()
            }
        }
    }

    private func presentErrorAlert(message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Retry", style: .default) { [weak self] _ in
            self?.viewModel.loadVenues()
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
}

// MARK: - VenueListViewModelDelegate

extension VenueListViewController: VenueListViewModelDelegate {

    func venueListViewModelDidUpdate(_ viewModel: VenueListViewModel) {
        render()
    }

    func venueListViewModel(_ viewModel: VenueListViewModel,
                            didChangeLoadingState state: VenueListViewModel.LoadingState) {
        render(loadingState: state)
    }

    func venueListViewModel(_ viewModel: VenueListViewModel,
                            didFailWith message: String) {
        presentErrorAlert(message: message)
    }
}

// MARK: - UITableViewDataSource & UITableViewDelegate

extension VenueListViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.numberOfVenues
    }

    func tableView(_ tableView: UITableView,
                   cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: VenueCell.reuseIdentifier,
            for: indexPath
        ) as? VenueCell else {
            assertionFailure("Failed to dequeue VenueCell")
            return UITableViewCell()
        }

        let cellViewModel = VenueCellViewModel(
            venue: viewModel.venue(at: indexPath.row),
            imageLoader: imageLoader
        )
        cell.configure(with: cellViewModel)
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        onSelectVenue(viewModel.venue(at: indexPath.row))
    }
}

// MARK: - UISearchResultsUpdating

extension VenueListViewController: UISearchResultsUpdating {

    func updateSearchResults(for searchController: UISearchController) {
        viewModel.updateSearchQuery(searchController.searchBar.text ?? "")
    }
}
