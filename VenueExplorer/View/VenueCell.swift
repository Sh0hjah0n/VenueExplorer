//
//  VenueCell.swift
//  VenueExplorer
//
//  Created by Shohjaxon Maxmudov on 28/04/26.
//

import UIKit

final class VenueCell: UITableViewCell {

    static let reuseIdentifier = "VenueCell"

    private let venueImageView = UIImageView()
    private let nameLabel = UILabel()
    private let descriptionLabel = UILabel()

    // Identifies the URL the cell is currently waiting on, so a late image
    // load from a previous configuration can be safely ignored after reuse.
    private var currentImageURL: String?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        currentImageURL = nil
        venueImageView.image = nil
        venueImageView.contentMode = .scaleAspectFill
        nameLabel.text = nil
        descriptionLabel.text = nil
    }

    private func setupViews() {
        venueImageView.contentMode = .scaleAspectFill
        venueImageView.clipsToBounds = true
        venueImageView.layer.cornerRadius = 8
        venueImageView.backgroundColor = .systemGray6

        nameLabel.font = UIFont.boldSystemFont(ofSize: 16)
        descriptionLabel.font = UIFont.systemFont(ofSize: 14)
        descriptionLabel.numberOfLines = 2
        descriptionLabel.textColor = .secondaryLabel

        [venueImageView, nameLabel, descriptionLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }

        NSLayoutConstraint.activate([
            venueImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),
            venueImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            venueImageView.widthAnchor.constraint(equalToConstant: 80),
            venueImageView.heightAnchor.constraint(equalToConstant: 80),

            nameLabel.leadingAnchor.constraint(equalTo: venueImageView.trailingAnchor, constant: 12),
            nameLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -12),
            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),

            descriptionLabel.leadingAnchor.constraint(equalTo: nameLabel.leadingAnchor),
            descriptionLabel.trailingAnchor.constraint(equalTo: nameLabel.trailingAnchor),
            descriptionLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            descriptionLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    func configure(with venue: Venue) {
        nameLabel.text = venue.name
        descriptionLabel.text = venue.shortDescription

        let urlString = venue.image
        currentImageURL = urlString

        VenueService.shared.loadImage(from: urlString) { [weak self] image in
            guard let self = self else { return }
            // Discard the result if the cell has been reused for a different venue.
            guard self.currentImageURL == urlString else { return }
            self.venueImageView.image = image ?? UIImage(systemName: "photo")
        }
    }
}
