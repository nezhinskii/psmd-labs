//
//  NetworkToastOverlay.swift
//  RickAndMortyApp
//
//  Created by ymayma on 04.11.2025.
//

import SwiftUI

struct NetworkToastOverlay: ViewModifier {
    @ObservedObject	var networkChecker: NetworkChecker = DIContainer.shared.sharedNetworkChecker
    
    func body(content: Content) -> some View {
        ZStack {
            content
            
            if !networkChecker.isNetworkAvailable {
                offlineBanner()
                    .zIndex(1)
            }
            
            if let message = networkChecker.toastMessage {
                restoreBanner(message: message)
                    .zIndex(2)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.easeInOut, value: networkChecker.toastMessage)
    }
    
    private func offlineBanner() -> some View {
        VStack {
            Spacer()
            Text("No Internet Connection")
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.red.opacity(0.85))
            .foregroundColor(.white)
            .cornerRadius(8)
            .padding(.horizontal)
            .padding(.bottom, 10)
        }
    }
    
    private func restoreBanner(message: String) -> some View {
        VStack {
            Spacer()
            Text(message)
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.green.opacity(0.85))
            .foregroundColor(.white)
            .cornerRadius(8)
            .padding(.horizontal)
            .padding(.bottom, 10)
        }
    }
}

extension View {
    func networkToastOverlay() -> some View {
        modifier(NetworkToastOverlay())
    }
}
