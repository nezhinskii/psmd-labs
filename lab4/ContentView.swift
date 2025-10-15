//
//  ContentView.swift
//  lab4
//
//  Created by ymayma on 15.10.2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ImageViewModel()

    var body: some View {
        VStack(spacing: 10) {
            Text("Image Manipulation App")
                .font(.title)
                .padding(.top)

            VStack {
                ImageSelectionView(viewModel: viewModel)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

            FilterControlView(viewModel: viewModel)
                .frame(maxWidth: .infinity)
                .background(Color.gray.opacity(0.1))
        }
    }
}

#Preview {
    ContentView()
}
