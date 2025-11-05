//
//  CharacterListViewModel.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//
import Foundation

final class CharacterListViewModel: ObservableObject {
    private let repository: CharacterRepository
    
    @Published var characters: [Character] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var currentPage = 1
    private var canLoadMore = true
    
    init(repository: CharacterRepository) {
        self.repository = repository
    }
    
    @MainActor
    func loadInitial() async {
        currentPage = 1
        characters = []
        canLoadMore = true
        await loadPage(1)
    }
    
    func onConnectionRestored() async {
        await loadPage(currentPage + 1)
    }
    
    func loadMoreIfNeeded(lastCharacter: Character) async {
        guard characters.last?.id == lastCharacter.id else { return }
        guard canLoadMore, !isLoading else { return }
        await loadPage(currentPage + 1)
    }
    
    func refresh() async { await loadInitial() }
    
    @MainActor
    private func loadPage(_ page: Int) async {
        isLoading = true
        errorMessage = nil
        
        do {
            let pageData = try await repository.fetchPage(page)
            if page == 1 {
                characters = pageData.characters
            } else {
                characters.append(contentsOf: pageData.characters)
            }
            currentPage = page
            canLoadMore = pageData.nextPageURL != nil
        } catch {
            errorMessage = "Error loading: \(error.localizedDescription)"
            if page == 1 { characters = [] }
            canLoadMore = false
        }
        isLoading = false
    }
}
