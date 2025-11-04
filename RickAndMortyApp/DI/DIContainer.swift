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
    
    private init() {
        let api = APIClient()
        let networkChecker = NetworkChecker.shared
        self.repository = CharacterRepositoryImpl(
            api: api,
            coreData: CoreDataManager.shared,
            networkChecker: networkChecker
        )
    }
    
    func makeListViewModel() -> CharacterListViewModel {
        CharacterListViewModel(repository: repository)
    }
}
