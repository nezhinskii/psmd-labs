//
//  RickAndMortyAppApp.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//

import SwiftUI

@main
struct RickAndMortyApp: App {
    @StateObject private var container = DIContainer()

    var body: some Scene {
        WindowGroup {
            CharacterListView(viewModel: container.makeListViewModel())
        }
    }
}
