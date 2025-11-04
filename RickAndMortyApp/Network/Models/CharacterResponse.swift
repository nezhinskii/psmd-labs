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
    let count: Int
    let pages: Int
    let next: String?
    let prev: String?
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
    let image: String
    let episode: [String]
    let url: String
    let created: String
}

struct APIOrigin: Decodable {
    let name: String
    let url: String?
}

struct APILocation: Decodable {
    let name: String
    let url: String?
}

extension APICharacter {
    func toDomain() -> Character {
        Character(
            id: id,
            name: name,
            status: status,
            species: species,
            gender: gender,
            imageURL: URL(string: image),
            originURL: URL(string: origin.url ?? ""),
            locationURL: URL(string: location.url ?? ""),
            originId: Character.extractId(from: URL(string: origin.url ?? "")),
            locationId: Character.extractId(from: URL(string: location.url ?? ""))
        )
    }
}
