//
//  APIConstants.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//
import Foundation

enum APIConstants {
    static let baseURL = URL(string: "https://rickandmortyapi.com/api")!
    static let characters = baseURL.appendingPathComponent("character")
}
