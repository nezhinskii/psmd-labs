//
//  GameViewModel.swift
//  lab3
//
//  Created by ymayma on 05.10.2025.
//

import Foundation
import SwiftUI

class GameViewModel: ObservableObject {
    @Published private(set) var playerGrid: [[CellState]]
    @Published private(set) var shotsGrid: [[CellState]]
    @Published private(set) var currentTurn: String
    @Published private(set) var lastMoveMessage: String
    @Published private(set) var isGameOver: Bool
    @Published private(set) var winner: String?
    
    private var humanPlayer: HumanPlayer
    private var computerPlayer: ComputerPlayer
    
    init() {
        self.humanPlayer = HumanPlayer(name: "Player")
        self.computerPlayer = ComputerPlayer(name: "Computer")
        self.playerGrid = []
        self.shotsGrid = []
        self.currentTurn = ""
        self.lastMoveMessage = ""
        self.isGameOver = false
        self.winner = nil
        
        reset()
    }
    
    func reset() {
        self.humanPlayer = HumanPlayer(name: "Player")
        self.computerPlayer = ComputerPlayer(name: "Computer")
        self.playerGrid = humanPlayer.grid.cells
        self.shotsGrid = humanPlayer.shotsGrid.cells
        self.currentTurn = humanPlayer.name
        self.lastMoveMessage = "Started a new game of Battleship! Your turn."
        self.isGameOver = false
        self.winner = nil
        
        updateGrids()
    }
    
    func makeMove(coordinate: Coordinate) {
        guard currentTurn == humanPlayer.name, !isGameOver else {
            self.lastMoveMessage = "Not your turn!"
            return
        }
        
        let opponentGrid = computerPlayer.grid
        let result = opponentGrid.attack(coordinate: coordinate)
        humanPlayer.shotsGrid.recordShot(coordinate: coordinate, result: result)
        
        lastMoveMessage = "You attacked \(coordinate.toString()): \(result.title)"
        
        if opponentGrid.isGameOver() {
            isGameOver = true
            winner = humanPlayer.name
            lastMoveMessage = "\(humanPlayer.name) won!"
            currentTurn = ""
        } else if result == .miss {
            currentTurn = computerPlayer.name
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                self?.performComputerMove()
            }
        }
        
        updateGrids()
    }
    
    private func performComputerMove() {
        guard currentTurn == computerPlayer.name, !isGameOver else { return }
        
        let (coordinate, result) = computerPlayer.makeMove(opponentGrid: humanPlayer.grid)
        lastMoveMessage = "\(computerPlayer.name) attacked \(coordinate.toString()): \(result.title)"
        
        if humanPlayer.grid.isGameOver() {
            isGameOver = true
            winner = computerPlayer.name
            lastMoveMessage = "\(computerPlayer.name) won!"
            currentTurn = ""
        } else if result == .miss {
            currentTurn = humanPlayer.name
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                self?.performComputerMove()
            }
        }
        
        updateGrids()
    }
    
    private func updateGrids() {
        self.playerGrid = humanPlayer.grid.cells
        self.shotsGrid = humanPlayer.shotsGrid.cells
    }
}
