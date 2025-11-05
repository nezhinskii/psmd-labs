//
//  CharacterListView.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//
import Foundation
import SwiftUI
import Kingfisher

struct CharacterListView: View {
    @StateObject private var viewModel: CharacterListViewModel
    @ObservedObject private var networkChecker: NetworkChecker = DIContainer.shared.sharedNetworkChecker
        
    init() {
        _viewModel = StateObject(wrappedValue: DIContainer.shared.makeListViewModel())
    }

    
    var body: some View {
        NavigationStack {
            Group {
                if viewModel.characters.isEmpty && viewModel.isLoading {
                    ProgressView("Loading...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if !viewModel.characters.isEmpty {
                    characterList
                } else if let error = viewModel.errorMessage {
                    errorView(message: error)
                } else {
                    emptyView
                }
            }
            .navigationTitle("Rick and Morty Characters")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                await viewModel.loadInitial()
            }
            .refreshable {
                Task {
                    await viewModel.refresh()
                }
            }
        }
    }
    

    private var characterList: some View {
        List(viewModel.characters) { character in
            CharacterRow(character: character)
                .onAppear {
                    Task{
                        await viewModel.loadMoreIfNeeded(lastCharacter: character)
                    }
                }
        }
        .overlay(alignment: .bottom) {
            if viewModel.isLoading && !viewModel.characters.isEmpty {
                ProgressView()
                    .padding()
            }
        }
        .onReceive(networkChecker.$toastMessage) { message in
            guard message != nil else { return }
            Task {
                await viewModel.onConnectionRestored()
            }
        }
    }
    
    private func errorView(message: String) -> some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundColor(.orange)
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            Button("Try again") {
                Task { await viewModel.refresh() }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.3")
                .font(.largeTitle)
                .foregroundColor(.secondary)
            Text("No data in cache")
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct CharacterRow: View {
    let character: Character
        
    var body: some View {
        NavigationLink(destination: CharacterDetailView(characterId: character.id)) {
            rowContent
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var rowContent: some View {
        HStack(spacing: 12) {
            KFImage(character.imageURL)
                .placeholder { Color.gray.opacity(0.3) }
                .resizable()
                .scaledToFill()
                .frame(width: 60, height: 60)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(character.name)
                    .font(.headline)
                    .lineLimit(1)
                
                statusBadge
                Text(character.species)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
    
    private var statusBadge: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(statusColor)
                .frame(width: 8, height: 8)
            Text(character.status)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    private var statusColor: Color {
        switch character.status {
        case "Alive": return .green
        case "Dead": return .red
        default: return .gray
        }
    }
}
