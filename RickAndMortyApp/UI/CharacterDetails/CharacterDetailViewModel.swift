//
//  CharacterDetailViewModel.swift
//  RickAndMortyApp
//
//  Created by ymayma on 05.11.2025.
//

import Foundation

final class CharacterDetailViewModel: ObservableObject {
    private let repository: CharacterRepository
    private let characterId: Int
    
    @Published var character: Character?
    @Published var origin: Location?
    @Published var location: Location?
    @Published var isLoading = true
    @Published var errorMessage: String?
    
    init(repository: CharacterRepository, characterId: Int) {
        self.repository = repository
        self.characterId = characterId
    }
    
    @MainActor
    func load() async {
        isLoading = true
        errorMessage = nil

        do {
            let char = try await repository.fetchCharacter(id: characterId)
            character = char

            async let originTask: () = loadLocationIfNeeded(id: char.originId, isOrigin: true)
            async let locationTask: () = loadLocationIfNeeded(id: char.locationId, isOrigin: false)

            try await (originTask, locationTask)

        } catch {
            errorMessage = "Failed to load details: \(error.localizedDescription)"
        }

        isLoading = false
    }

    private func loadLocationIfNeeded(id: Int?, isOrigin: Bool) async {
        guard let id = id, id > 0 else {
            await MainActor.run {
                if isOrigin { origin = nil } else { location = nil }
            }
            return
        }

        do {
            let loc = try await repository.fetchLocation(id: id)
            await MainActor.run {
                if isOrigin { origin = loc } else { location = loc }
            }
        } catch {
            await MainActor.run {
                if isOrigin { origin = nil } else { location = nil }
            }
        }
    }
}
