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
    private let networkChecker: NetworkChecker

    init(
        api: APIClientProtocol,
        coreData: CoreDataManager,
        networkChecker: NetworkChecker
    ) {
        self.api = api
        self.coreData = coreData
        self.networkChecker = networkChecker
    }

    func fetchPage(_ page: Int) async throws -> CharacterPage {
        var url: URL {
            var components = URLComponents(url: APIConstants.characters, resolvingAgainstBaseURL: false)!
            components.queryItems = [URLQueryItem(name: "page", value: "\(page)")]
            return components.url!
        }
        
        if await self.networkChecker.isNetworkAvailable {
            let response = try await api.get(APICharacterResponse.self, url: url)
            
            let characters = response.results.map { $0.toDomain() }
            
            await coreData.save(
                characters: characters,
                page: page,
                nextURL: URL(string: response.info.next ?? "")
            )
            
            return CharacterPage(characters: characters, nextPageURL: URL(string: response.info.next ?? ""))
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
