//
//  NetworkChecker.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//

import Network
import Combine
import Foundation

final class NetworkChecker: ObservableObject {
    static let shared = NetworkChecker()
    
    @Published var isNetworkAvailable = true
    @Published var toastMessage: String?
    
    private let monitor = NWPathMonitor()
    private var cancellables = Set<AnyCancellable>()
    
    private init() {
        startMonitoring()
    }
    
    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                let wasAvailable = self?.isNetworkAvailable ?? true
                let nowAvailable = path.status == .satisfied
                
                self?.isNetworkAvailable = nowAvailable
                
                if nowAvailable && !wasAvailable {
                    self?.show("Internet connection restored", duration: 2.0)
                } else if !nowAvailable && wasAvailable {
//                    self?.show("Network connection lost", duration: 2.0)
                }
            }
        }
        
        let queue = DispatchQueue(label: "NetworkMonitor")
        monitor.start(queue: queue)
    }
    
    func show(_ text: String, duration: TimeInterval = 2.0) {
        toastMessage = text
        Task {
            try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
            await MainActor.run {
                self.toastMessage = nil
            }
        }
    }
}
