//
//  ImageViewModel.swift
//  lab4
//
//  Created by ymayma on 15.10.2025.
//

import SwiftUI
import PhotosUI
import Combine

class ImageViewModel: ObservableObject {
    @Published var selectedPickerItem: PhotosPickerItem?
    @Published var currentImage: UIImage?
    @Published var originalImage: UIImage?
    @Published var hue: Float = 0.0
    @Published var brightness: Float = 0.0
    @Published var contrast: Float = 1.0
    @Published var saturation: Float = 1.0
    @Published var selectedExtraFilter: ExtraFilter? = nil
    
    enum ExtraFilter: String, CaseIterable {
        case sepia = "Sepia"
        case blur = "Blur"
        case vignette = "Vignette"
        case reset = "Reset"
    }

    private let imageFilter = ImageFilter()
    
    private func reset(){
        hue = 0.0
        brightness = 0.0
        contrast = 1.0
        saturation = 1.0
        currentImage = originalImage
    }
    
    @MainActor
    func loadImage(from item: PhotosPickerItem?) async {
        guard let item = item else { return }
        if let imageData = try? await item.loadTransferable(type: Data.self) {
            if let image = UIImage(data: imageData) {
                currentImage = image
                originalImage = image
                reset()
            }
        } else {
            print("Failed to load image \(item)")
            currentImage = nil
        }
    }

    @MainActor
    func applyFilters() {
        selectedExtraFilter = nil
        guard let uiImage = originalImage else { return }
        if let filteredImage = imageFilter.applyHueAdjust(to: uiImage, hue: hue) {
            if let colorCorrected = imageFilter.applyColorControls(to: filteredImage, brightness: brightness, contrast: contrast, saturation: saturation) {
                currentImage = colorCorrected
            }
        }
    }
    
    @MainActor
    func applyExtraFilter(_ filter: ExtraFilter?) {
        guard let original = originalImage else { return }
        self.selectedExtraFilter = filter
        switch filter {
        case .sepia:
            if let sepiaImage = imageFilter.applySepiaTone(to: original, intensity: 0.8) {
                currentImage = sepiaImage
            }
        case .blur:
            if let blurImage = imageFilter.applyBlur(to: original, radius: 20.0) {
                currentImage = blurImage
            }
        case .vignette:
            if let vignetteImage = imageFilter.applyVignette(to: original, intensity: 2.5) {
                currentImage = vignetteImage
            }
        case .reset, .none:
            self.reset()
        }
    }
    
    @MainActor
    func saveImage(completion: @escaping (String) -> Void) {
        guard let uiImage = currentImage else {
            completion("No image to save")
            return
        }
        Task {
            do {
                try await PHPhotoLibrary.shared().performChanges {
                    let _ = PHAssetChangeRequest.creationRequestForAsset(from: uiImage)
                }
                completion("Image saved")	
            } catch {
                completion("Error: \(error.localizedDescription)")
            }
        }
    }
}
