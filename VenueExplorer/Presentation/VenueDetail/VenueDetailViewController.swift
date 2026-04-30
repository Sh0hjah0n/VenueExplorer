//
//  VenueDetailViewController.swift
//  VenueExplorer
//
//  Renders a `VenueDetailViewModel`. Owns no business logic; it only
//  binds to the view model and reflects its state.
//

import UIKit

final class VenueDetailViewController: UIViewController {

    // MARK: - Layout constants

    private enum Layout {
        static let imageHeight: CGFloat = 300
        static let descriptionPadding: CGFloat = 20
        static let descriptionTopSpacing: CGFloat = 20
        static let descriptionFont: UIFont = .systemFont(ofSize: 16)
    }

    private static let placeholderImage = UIImage(systemName: "photo")

    // MARK: - Dependencies

    private let viewModel: VenueDetailViewModel

    // MARK: - Subviews

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let imageView = UIImageView()
    private let descriptionLabel = UILabel()
    private let activityIndicator = UIActivityIndicatorView(style: .medium)

    // MARK: - Init

    init(viewModel: VenueDetailViewModel) {
        self.viewModel = viewModel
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
        bindViewModel()
        viewModel.loadImage()
    }

    // MARK: - Setup

    private func configureNavigationBar() {
        title = viewModel.title
        view.backgroundColor = .systemBackground
    }

    private func configureSubviews() {
        scrollView.showsVerticalScrollIndicator = false

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .systemGray6

        activityIndicator.hidesWhenStopped = true
        activityIndicator.color = .systemBlue

        descriptionLabel.text = viewModel.description
        descriptionLabel.font = Layout.descriptionFont
        descriptionLabel.textColor = .label
        descriptionLabel.numberOfLines = 0
        descriptionLabel.textAlignment = .left

        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(imageView)
        contentView.addSubview(descriptionLabel)
        imageView.addSubview(activityIndicator)
    }

    private func configureLayout() {
        [scrollView, contentView, imageView, descriptionLabel, activityIndicator].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),

            imageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            imageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            imageView.heightAnchor.constraint(equalToConstant: Layout.imageHeight),

            activityIndicator.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: imageView.centerYAnchor),

            descriptionLabel.topAnchor.constraint(
                equalTo: imageView.bottomAnchor,
                constant: Layout.descriptionTopSpacing
            ),
            descriptionLabel.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: Layout.descriptionPadding
            ),
            descriptionLabel.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -Layout.descriptionPadding
            ),
            descriptionLabel.bottomAnchor.constraint(
                equalTo: contentView.bottomAnchor,
                constant: -Layout.descriptionPadding
            )
        ])
    }

    private func bindViewModel() {
        viewModel.delegate = self
    }

    // MARK: - Rendering

    private func render(image: UIImage?) {
        if let image = image {
            imageView.image = image
            imageView.contentMode = .scaleAspectFill
            imageView.tintColor = nil
        } else {
            imageView.image = Self.placeholderImage
            imageView.tintColor = .systemGray
            imageView.contentMode = .center
        }
    }
}

// MARK: - VenueDetailViewModelDelegate

extension VenueDetailViewController: VenueDetailViewModelDelegate {

    func venueDetailViewModel(_ viewModel: VenueDetailViewModel,
                              didChangeImageLoading isLoading: Bool) {
        if isLoading {
            activityIndicator.startAnimating()
        } else {
            activityIndicator.stopAnimating()
        }
    }

    func venueDetailViewModel(_ viewModel: VenueDetailViewModel,
                              didLoadImage image: UIImage?) {
        render(image: image)
    }
}
