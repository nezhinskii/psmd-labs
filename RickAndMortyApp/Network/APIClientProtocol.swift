//
//  APIClientProtocol.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//
import Foundation

protocol APIClientProtocol {
    func get<T: Decodable>(_ type: T.Type, url: URL) async throws -> T
}
