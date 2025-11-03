//
//  CharacterResponse.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//

import Foundation

struct APICharacterResponse: Decodable {
    let info: APIInfo
    let results: [APICharacter]
}

struct APIInfo: Decodable {
    let next: URL?
}

struct APICharacter: Decodable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let type: String
    let gender: String
    let origin: APIOrigin
    let location: APILocation
    let image: URL
    let episode: [URL]
    let url: URL
    let created: String
}

struct APIOrigin: Decodable {
    let name: String
    let url: URL
}

struct APILocation: Decodable {
    let name: String
    let url: URL
}

extension APICharacter {
    func toDomain() -> Character {
        Character(
            id: id,
            name: name,
            status: status,
            species: species,
            gender: gender,
            imageURL: image,
            originURL: origin.url,
            locationURL: location.url,
            originId: Character.extractId(from: origin.url),
            locationId: Character.extractId(from: location.url)
        )
    }
}
