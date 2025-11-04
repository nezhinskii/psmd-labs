//
//  NetworkToastOverlay.swift
//  RickAndMortyApp
//
//  Created by ymayma on 04.11.2025.
//

import SwiftUI

struct NetworkToastOverlay: ViewModifier {
    var networkChecker: NetworkChecker = NetworkChecker.shared
    
    func body(content: Content) -> some View {
        ZStack {
            content
            
            if let message = networkChecker.toastMessage {
                VStack {
                    Spacer()
                    Text(message)
                        .padding()
                        .background(networkChecker.isNetworkAvailable ? Color.green.opacity(0.7) : Color.red.opacity(0.7))
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        .padding()
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                .zIndex(1)
            }
        }
        .animation(.easeInOut, value: networkChecker.toastMessage)
    }
}

extension View {
    func networkToastOverlay() -> some View {
        modifier(NetworkToastOverlay())
    }
}
