//
//  CharacterRepositoryImpl.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//

import Foundation

final class CharacterRepositoryImpl: CharacterRepository {
    private let api: APIClientProtocol
    private let coreData: CoreDataManager
    private let networkChecker: NetworkCheckerProtocol

    init(
        api: APIClientProtocol,
        coreData: CoreDataManager,
        networkChecker: NetworkCheckerProtocol
    ) {
        self.api = api
        self.coreData = coreData
        self.networkChecker = networkChecker
    }
    
    static let baseURL = URL(string: "https://rickandmortyapi.com/api")!
    static let characters = baseURL.appendingPathComponent("character")

    func fetchPage(_ page: Int) async throws -> CharacterPage {
        var url: URL {
            var components = URLComponents(url: APIConstants.characters, resolvingAgainstBaseURL: false)!
            components.queryItems = [URLQueryItem(name: "page", value: "\(page)")]
            return components.url!
        }
        
        if networkChecker.isNetworkAvailable {
            let response = try await api.get(APICharacterResponse.self, url: url)
            
            let characters = response.results.map { $0.toDomain() }
            
            coreData.save(
                characters: characters,
                page: page,
                nextURL: response.info.next
            )
            
            return CharacterPage(characters: characters, nextPageURL: response.info.next)
        } else {
            guard let cached = coreData.getPage(page) else {
                throw NSError(
                    domain: "Offline",
                    code: -1,
                    userInfo: [NSLocalizedDescriptionKey: "No page \(page) in cache"]
                )
            }
            return cached
        }
    }
    
    func fetchCharacter(id: Int) async throws -> Character { fatalError() }
    func fetchLocation(from url: URL) async throws -> Location { fatalError() }
}
