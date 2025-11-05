//
//  CharacterDetailView.swift
//  RickAndMortyApp
//
//  Created by ymayma on 05.11.2025.
//
import SwiftUI
import Kingfisher


struct CharacterDetailView: View {
    @StateObject private var viewModel: CharacterDetailViewModel
    @ObservedObject private var networkChecker: NetworkChecker = DIContainer.shared.sharedNetworkChecker
    
    init(characterId: Int) {
        _viewModel = StateObject(wrappedValue: DIContainer.shared.makeDetailViewModel(for: characterId))
    }
    
    var body: some View {
        ZStack {
            if viewModel.isLoading {
                ProgressView("Loading character...")
                    .scaleEffect(1.2)
                    .progressViewStyle(.circular)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemBackground))
            } else if let character = viewModel.character {
                ScrollView {
                    VStack(spacing: 24) {
                        avatarSection(character: character)
                        infoRow(title: "Status", value: character.status, badgeColor: statusColor(for: character.status))
                        infoRow(title: "Species", value: character.species)
                        infoRow(title: "Gender", value: character.gender)
                        
                        Divider().padding(.horizontal)
                        
                        locationSection(title: "Origin", location: viewModel.origin)
                        locationSection(title: "Current Location", location: viewModel.location)
                        
                        Spacer(minLength: 40)
                    }
                    .padding()
                }
            } else if let error = viewModel.errorMessage {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    Text(error)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                    Button("Retry") {
                        Task { await viewModel.load() }
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding()
            }
        }
        .navigationTitle("Character")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.load()
        }.onReceive(networkChecker.$toastMessage) { message in
            guard message != nil else { return }
            Task {
                await viewModel.load()
            }
        }
    }
    
    private func avatarSection(character: Character) -> some View {
        VStack(spacing: 12) {
            KFImage(character.imageURL)
                .resizable()
                .scaledToFill()
                .frame(width: 160, height: 160)
                .clipShape(Circle())
                .overlay(Circle().stroke(Color.secondary.opacity(0.2), lineWidth: 3))
            
            Text(character.name)
                .font(.title2)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
    }
    
    private func infoRow(title: String, value: String, badgeColor: Color? = nil) -> some View {
        HStack {
            Text(title + ":")
                .foregroundColor(.secondary)
                .frame(width: 100, alignment: .leading)
            
            Spacer()
            
            if let color = badgeColor {
                HStack(spacing: 6) {
                    Circle().fill(color).frame(width: 10, height: 10)
                    Text(value).fontWeight(.medium)
                }
            } else {
                Text(value)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.08))
        .cornerRadius(12)
    }
    
    private func locationSection(title: String, location: Location?) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.headline)

            if let loc = location {
                VStack(alignment: .leading, spacing: 4) {
                    Text(loc.name).font(.subheadline).fontWeight(.semibold)
                    Text("Type: \(loc.type)")
                    Text("Dimension: \(loc.dimension)")
                }
                .foregroundColor(.secondary)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(10)
            } else {
                Text("Not specified")
                    .italic()
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color.secondary.opacity(0.05))
        .cornerRadius(12)
    }
    
    private func statusColor(for status: String) -> Color {
        switch status {
        case "Alive": return .green
        case "Dead": return .red
        default: return .gray
        }
    }
}
