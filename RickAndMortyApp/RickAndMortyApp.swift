//
//  RickAndMortyAppApp.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//

import SwiftUI

@main
struct RickAndMortyApp: App {
    @StateObject private var networkChecker = NetworkChecker.shared
    
    var body: some Scene {
        WindowGroup {
            CharacterListView()
                .networkToastOverlay()
        }
    }
}
