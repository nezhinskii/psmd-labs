//
//  APIClient.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//

import Foundation

final class APIClient: APIClientProtocol {
    private let session = URLSession.shared
    
    func get<T: Decodable>(_ type: T.Type, url: URL) async throws -> T {
        let (data, response) = try await session.data(from: url)
        
        guard let http = response as? HTTPURLResponse, 200..<300 ~= http.statusCode else {
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode(T.self, from: data)
    }
}
