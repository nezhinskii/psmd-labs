//
//  NetworkChecker.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//

import Network

final class NetworkChecker: NetworkCheckerProtocol {
    private let monitor = NWPathMonitor()
    private var isAvailable = true
    
    init() {
        monitor.pathUpdateHandler = { [weak self] path in
            self?.isAvailable = path.status == .satisfied
        }
        let queue = DispatchQueue(label: "NetworkMonitor")
        monitor.start(queue: queue)
    }
    
    var isNetworkAvailable: Bool { isAvailable }
    
    deinit {
        monitor.cancel()
    }
}
