//
//  CharacterRepository.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//

import Foundation

protocol CharacterRepository {
    func fetchPage(_ page: Int) async throws -> CharacterPage
    func fetchCharacter(id: Int) async throws -> Character
    func fetchLocation(from url: URL) async throws -> Location
}
