//
//  FilterControlView.swift
//  lab4
//
//  Created by ymayma on 15.10.2025.
//

import SwiftUI

struct FilterControlView: View {
    @ObservedObject var viewModel: ImageViewModel
    @State private var selectedFilter: FilterType? = .hue
    @State private var debouncer: Debouncer = Debouncer(delay: 0.2)

    enum FilterType: String, CaseIterable {
        case hue = "Hue"
        case brightness = "Br"
        case contrast = "Ct"
        case saturation = "Sat"
    }

    var body: some View {
        VStack(spacing: 10) {
            if let filter = selectedFilter {
                Slider(
                    value: binding(for: filter),
                    in: range(for: filter),
                    step: 0.1
                ) { Text(filter.rawValue) }
                    .onChange(of: value(for: filter)) { newValue in
                    debouncer.debounce {
                        Task {
                            viewModel.applyFilters()
                        }
                    }
                }
            } else {
                Text("Select a filter")
                    .foregroundColor(.gray)
            }

            HStack(spacing: 10) {
                ForEach(FilterType.allCases, id: \.self) { filter in
                    Button(action: { selectedFilter = filter }) {
                        Text("\(filter.rawValue): \(String(format: "%.1f", value(for: filter)))")
                            .padding(5)
                            .background(selectedFilter == filter ? Color.blue.opacity(0.2) : Color.clear)
                            .cornerRadius(5)
                    }
                }
            }

            HStack(spacing: 10) {
                ForEach(ImageViewModel.ExtraFilter.allCases, id: \.self) { filter in
                    Button(action: {
                        Task {
                            viewModel.applyExtraFilter(filter)
                        }
                    }) {
                        Text(filter.rawValue)
                            .padding(5)
                            .background(viewModel.selectedExtraFilter == filter && filter != .reset ? Color.blue.opacity(0.2) : Color.clear)
                            .cornerRadius(5)
                    }
                }
            }
            .frame(height: 40)
        }
        .padding()
    }

    private func binding(for filter: FilterType) -> Binding<Float> {
        switch filter {
            case .hue: return $viewModel.hue
            case .brightness: return $viewModel.brightness
            case .contrast: return $viewModel.contrast
            case .saturation: return $viewModel.saturation
        }
    }

    private func range(for filter: FilterType) -> ClosedRange<Float> {
        switch filter {
            case .hue: return -3.14...3.14
            case .brightness: return -1.0...1.0
            case .contrast: return 0.0...2.0
            case .saturation: return 0.0...2.0
        }
    }

    private func value(for filter: FilterType) -> Float {
        switch filter {
            case .hue: return viewModel.hue
            case .brightness: return viewModel.brightness
            case .contrast: return viewModel.contrast
            case .saturation: return viewModel.saturation
        }
    }
}
