//
//  CharacterListViewModel.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//
import Foundation

@MainActor
final class CharacterListViewModel: ObservableObject {
    private let repository: CharacterRepository
    
    init(repository: CharacterRepository) {
        self.repository = repository
    }
}
