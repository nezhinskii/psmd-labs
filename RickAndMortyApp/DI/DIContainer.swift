//
//  DependencyContainer.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//
import Foundation

@MainActor
final class DIContainer: ObservableObject {
    private let repository: CharacterRepository
    
    init() {
        let api = APIClient()
        let networkChecker = NetworkChecker()
        let coreData = CoreDataManager.shared
        self.repository = CharacterRepositoryImpl(
            api: api,
            coreData: coreData,
            networkChecker: networkChecker
        )
    }
    
    func makeListViewModel() -> CharacterListViewModel {
        CharacterListViewModel(repository: repository)
    }
}
