//
//  Venue.swift
//  VenueExplorer
//
//  Domain model representing a single venue.
//

import Foundation

struct Venue: Equatable, Identifiable {
    let id: Int
    let name: String
    let shortDescription: String
    let longDescription: String
    let imageURL: URL?
}

// MARK: - Decodable

extension Venue: Decodable {

    private enum CodingKeys: String, CodingKey {
        case id
        case name
        case shortDescription
        case longDescription
        case image
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(Int.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        shortDescription = try container.decode(String.self, forKey: .shortDescription)
        longDescription = try container.decode(String.self, forKey: .longDescription)

        let rawImage = try container.decodeIfPresent(String.self, forKey: .image)
        imageURL = rawImage.flatMap(URL.init(string:))
    }
}
