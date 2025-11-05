//
//  DependencyContainer.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//

import Foundation

final class DIContainer {
    static let shared = DIContainer()
    
    private let repository: CharacterRepository
    
    private let networkChecker = NetworkChecker.shared
        
    var sharedNetworkChecker: NetworkChecker {
        get {
            return networkChecker
        }
    }
    
    private init() {
        let api = APIClient()
        self.repository = CharacterRepositoryImpl(
            api: api,
            coreData: CoreDataManager.shared,
            networkChecker: networkChecker
        )
    }
    
    func makeListViewModel() -> CharacterListViewModel {
        CharacterListViewModel(repository: repository)
    }
    
    func makeDetailViewModel(for characterId: Int) -> CharacterDetailViewModel {
        CharacterDetailViewModel(repository: repository, characterId: characterId)
    }
}
