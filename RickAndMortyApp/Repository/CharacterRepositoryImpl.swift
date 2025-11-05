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
        
        if self.networkChecker.isNetworkAvailable {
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
    
    func fetchCharacter(id: Int) async throws -> Character {
        if networkChecker.isNetworkAvailable {
            let url = APIConstants.baseURL.appendingPathComponent("character/\(id)")
            let apiChar = try await api.get(APICharacter.self, url: url)
            let domainChar = apiChar.toDomain()
            await coreData.save(character: domainChar)
            return domainChar
        }
        
        guard let cached = coreData.getCharacter(id: id) else {
            throw NSError(
                domain: "Offline",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Character not in cache"]
            )
        }
        
        return cached
    }
    
    func fetchLocation(id: Int) async throws -> Location {
        if networkChecker.isNetworkAvailable {
            let url = APIConstants.baseURL.appendingPathComponent("location/\(id)")
            let apiLoc = try await api.get(APILocationResponse.self, url: url)
            let domain = apiLoc.toDomain()
            await coreData.save(location: domain)
            return domain
        }
        
        guard let cached = coreData.getLocation(id: id) else {
            throw NSError(
                domain: "Offline",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Location not in cache"]
            )
        }
    
        return cached
    }
}
