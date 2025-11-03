//
//  CharacterListView.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//
import Foundation
import SwiftUI

struct CharacterListView: View {
    @StateObject private var viewModel: CharacterListViewModel
        
    init(viewModel: CharacterListViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        Text("")
    }
}
