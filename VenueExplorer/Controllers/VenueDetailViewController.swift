//
//  VenueDetailViewController.swift
//  VenueExplorer
//
//  Created by Shohjaxon Maxmudov on 28/04/26.
//

import UIKit

final class VenueDetailViewController: UIViewController {

    // MARK: - Properties
    var venue: Venue?

    // MARK: - UI Elements
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let imageView = UIImageView()
    private let descriptionLabel = UILabel()
    private let activityIndicator = UIActivityIndicatorView(style: .medium)

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupViews()
        setupConstraints()
        loadData()
    }

    // MARK: - Setup UI
    private func setupViews() {
        view.backgroundColor = .systemBackground
        title = venue?.name ?? "Detail"

        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)

        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.backgroundColor = .systemGray6
        contentView.addSubview(imageView)

        activityIndicator.hidesWhenStopped = true
        activityIndicator.color = .systemBlue
        imageView.addSubview(activityIndicator)

        descriptionLabel.font = UIFont.systemFont(ofSize: 16)
        descriptionLabel.textColor = .label
        descriptionLabel.numberOfLines = 0
        descriptionLabel.textAlignment = .left
        contentView.addSubview(descriptionLabel)
    }

    private func setupConstraints() {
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
            imageView.heightAnchor.constraint(equalToConstant: 300),

            activityIndicator.centerXAnchor.constraint(equalTo: imageView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: imageView.centerYAnchor),

            descriptionLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 20),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            descriptionLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }

    // MARK: - Load Data
    private func loadData() {
        guard let venue = venue else { return }

        descriptionLabel.text = venue.longDescription

        activityIndicator.startAnimating()
        VenueService.shared.loadImage(from: venue.image) { [weak self] image in
            guard let self = self else { return }
            self.activityIndicator.stopAnimating()

            if let image = image {
                self.imageView.image = image
                self.imageView.contentMode = .scaleAspectFill
            } else {
                self.imageView.image = UIImage(systemName: "photo")
                self.imageView.tintColor = .systemGray
                self.imageView.contentMode = .center
            }
        }
    }
}
