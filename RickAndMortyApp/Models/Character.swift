//
//  Character.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//

import Foundation

struct Character: Identifiable, Equatable {
    let id: Int
    let name: String
    let status: String
    let species: String
    let gender: String
    let imageURL: URL?
    let originURL: URL?
    let locationURL: URL?
    var originId: Int?
    var locationId: Int?
    
    static func extractId(from url: URL?) -> Int? {
        guard let url = url else { return nil }
        return Int(url.lastPathComponent)
    }
}
