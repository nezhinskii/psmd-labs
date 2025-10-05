//
//  ContentView.swift
//  lab3
//
//  Created by ymayma on 05.10.2025.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = GameViewModel()
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 5) {
                    Text("Battleship")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text(viewModel.isGameOver ? "Game Over" : "\(viewModel.currentTurn)'s Turn")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text("Your Board")
                        .font(.headline)
                    GridView(
                        grid: viewModel.playerGrid,
                        isPlayerGrid: true,
                        onCellTap: nil,
                        cellSize: min(geometry.size.width / 14, 23)
                    )
                    
                    Text("Opponent's Board")
                        .font(.headline)
                    GridView(
                        grid: viewModel.shotsGrid,
                        isPlayerGrid: false,
                        onCellTap: { coordinate in
                            viewModel.makeMove(coordinate: coordinate)
                        },
                        cellSize: min(geometry.size.width / 12, 30)
                    )
                    .disabled(viewModel.isGameOver)
                    
                    Text(viewModel.lastMoveMessage)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .padding(.vertical, 10)
                        .multilineTextAlignment(.center)
                    

                    Button(action: {
                        viewModel.reset()
                    }) {
                        Text("Restart")
                            .font(.title2)
                            .padding(10)
                            .frame(maxWidth: .infinity)
                            .foregroundColor(.white)
                            .background(Color.blue)
                            .cornerRadius(10)
                            .padding(.horizontal)
                    }
                }
            }
        }
    }
}

struct GridView: View {
    let grid: [[CellState]]
    let isPlayerGrid: Bool
    let onCellTap: ((Coordinate) -> Void)?
    let cellSize: CGFloat
    
    var body: some View {
        VStack(spacing: 2) {
            HStack(spacing: 2) {
                Text("")
                    .frame(width: cellSize, height: cellSize)
                ForEach(0..<Coordinate.gridSize, id: \.self) { x in
                    Text(String(Coordinate.letters[Coordinate.letters.index(Coordinate.letters.startIndex, offsetBy: x)]))
                        .frame(width: cellSize, height: cellSize)
                        .font(.system(size: cellSize * 0.6))
                }
            }
            
            ForEach(0..<Coordinate.gridSize, id: \.self) { y in
                HStack(spacing: 2) {
                    Text("\(y + 1)")
                        .frame(width: cellSize, height: cellSize)
                        .font(.system(size: cellSize * 0.6))
                    
                    ForEach(0..<Coordinate.gridSize, id: \.self) { x in
                        CellView(
                            state: grid[y][x],
                            isPlayerGrid: isPlayerGrid,
                            onTap: onCellTap.map { tap in
                                { tap(Coordinate(x: x, y: y)) }
                            },
                            fontSize: cellSize * 0.6
                        )
                        .frame(width: cellSize, height: cellSize)
                    }
                }
            }
        }
    }
}

struct CellView: View {
    let state: CellState
    let isPlayerGrid: Bool
    let onTap: (() -> Void)?
    let fontSize: CGFloat
    
    var body: some View {
        Button(action: {
            onTap?()
        }) {
            Text(cellText)
                .font(.system(size: fontSize))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(cellColor)
                .foregroundColor(.gray)
                .border(Color.black, width: 0.5)
        }
        .disabled(onTap == nil || state == .hit || state == .miss)
    }
    
    private var cellText: String {
        if isPlayerGrid {
            switch state {
                case .empty: return ""
                case .ship: return "S"
                case .hit: return "H"
                case .miss: return "M"
            }
        } else {
            switch state {
                case .empty: return ""
                case .ship: return "S"
                case .hit: return "H"
                case .miss: return "M"
            }
        }
    }
    
    private var cellColor: Color {
        if isPlayerGrid {
            switch state {
            case .empty: return .blue.opacity(0.3)
            case .ship: return .green
            case .hit: return .red
            case .miss: return .white
            }
        } else {
            switch state {
            case .empty: return .blue.opacity(0.3)
            case .ship: return .red
            case .hit: return .red
            case .miss: return .white
            }
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .previewDevice("iPhone 14")
        ContentView()
            .previewDevice("iPhone SE (3rd generation)")
    }
}
