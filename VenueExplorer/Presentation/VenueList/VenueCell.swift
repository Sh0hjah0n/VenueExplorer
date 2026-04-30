//
//  VenueCell.swift
//  VenueExplorer
//
//  Pure view: receives a `VenueCellViewModel` and renders it. No
//  knowledge of networking or services.
//

import UIKit

final class VenueCell: UITableViewCell {

    static let reuseIdentifier = String(describing: VenueCell.self)

    // MARK: - Layout constants

    private enum Layout {
        static let horizontalPadding: CGFloat = 12
        static let verticalPadding: CGFloat = 12
        static let interItemSpacing: CGFloat = 12
        static let imageSize: CGFloat = 80
        static let imageCornerRadius: CGFloat = 8
        static let titleFont: UIFont = .boldSystemFont(ofSize: 16)
        static let subtitleFont: UIFont = .systemFont(ofSize: 14)
    }

    private static let placeholderImage = UIImage(systemName: "photo")

    // MARK: - Subviews

    private let venueImageView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()

    // MARK: - State

    private var viewModel: VenueCellViewModel?
    private var pendingImageURL: URL?

    // MARK: - Lifecycle

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configureSubviews()
        configureLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        viewModel?.cancelImageLoad()
        viewModel = nil
        pendingImageURL = nil
        venueImageView.image = nil
        titleLabel.text = nil
        subtitleLabel.text = nil
    }

    // MARK: - Configuration

    func configure(with viewModel: VenueCellViewModel) {
        self.viewModel = viewModel
        titleLabel.text = viewModel.title
        subtitleLabel.text = viewModel.subtitle
        venueImageView.image = Self.placeholderImage

        let requestedURL = viewModel.imageURL
        pendingImageURL = requestedURL

        viewModel.loadImage { [weak self] image in
            guard let self = self,
                  self.pendingImageURL == requestedURL else { return }
            self.venueImageView.image = image ?? Self.placeholderImage
        }
    }

    // MARK: - View setup

    private func configureSubviews() {
        venueImageView.contentMode = .scaleAspectFill
        venueImageView.clipsToBounds = true
        venueImageView.layer.cornerRadius = Layout.imageCornerRadius
        venueImageView.backgroundColor = .systemGray6

        titleLabel.font = Layout.titleFont
        titleLabel.textColor = .label

        subtitleLabel.font = Layout.subtitleFont
        subtitleLabel.textColor = .secondaryLabel
        subtitleLabel.numberOfLines = 2

        [venueImageView, titleLabel, subtitleLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
    }

    private func configureLayout() {
        NSLayoutConstraint.activate([
            venueImageView.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: Layout.horizontalPadding
            ),
            venueImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            venueImageView.widthAnchor.constraint(equalToConstant: Layout.imageSize),
            venueImageView.heightAnchor.constraint(equalToConstant: Layout.imageSize),

            titleLabel.leadingAnchor.constraint(
                equalTo: venueImageView.trailingAnchor,
                constant: Layout.interItemSpacing
            ),
            titleLabel.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -Layout.horizontalPadding
            ),
            titleLabel.topAnchor.constraint(
                equalTo: contentView.topAnchor,
                constant: Layout.verticalPadding
            ),

            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),
            subtitleLabel.topAnchor.constraint(
                equalTo: titleLabel.bottomAnchor,
                constant: 4
            ),
            subtitleLabel.bottomAnchor.constraint(
                lessThanOrEqualTo: contentView.bottomAnchor,
                constant: -Layout.verticalPadding
            )
        ])
    }
}
