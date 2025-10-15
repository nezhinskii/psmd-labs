//
//  ImageSelectionView.swift
//  lab4
//
//  Created by ymayma on 15.10.2025.
//

import SwiftUI
import PhotosUI

struct ImageSelectionView: View {
    @ObservedObject var viewModel: ImageViewModel
    @State private var toastMessage: String?
   @State private var showToast = false
    
    var body: some View {
        VStack {
            if let image = viewModel.currentImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .aspectRatio(contentMode: .fit)
            } else {
                Text("No image selected")
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, minHeight: 400)
                    .padding()
                    .background(Color.gray.opacity(0.1))
            }

            HStack {
                PhotosPicker("Select Image", selection: $viewModel.selectedPickerItem, matching: .images)
                    .buttonStyle(.bordered)
                    .frame(width: 200)
                    .onChange(of: viewModel.selectedPickerItem) {
                        newItem in Task {
                            await viewModel.loadImage(from: newItem)
                        }
                    }
                Button("Save Image") {
                        viewModel.saveImage { message in
                            toastMessage = message
                            showToast = true
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                                withAnimation {
                                    showToast = false
                                    toastMessage = nil
                                }
                            }
                        }
                    }
                    .buttonStyle(.bordered)
                    .frame(width: 200)
            }
        }
        .overlay {
            if showToast, let message = toastMessage {
                VStack {
                    Spacer()
                    Text(message)
                        .foregroundColor(.white)
                        .padding()
                        .background(Color.black.opacity(0.7))
                        .cornerRadius(10)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.bottom, 100)
                }
            }
        }
    }
}
