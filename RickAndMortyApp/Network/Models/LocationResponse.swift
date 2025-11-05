//
//  LocationResponse.swift
//  RickAndMortyApp
//
//  Created by ymayma on 05.11.2025.
//

struct APILocationResponse: Decodable {
    let id: Int
    let name: String
    let type: String
    let dimension: String
    let residents: [String]
    let url: String
    let created: String
}

extension APILocationResponse {
    func toDomain() -> Location {
        Location(
            id: id,
            name: name,
            type: type,
            dimension: dimension
        )
    }
}
