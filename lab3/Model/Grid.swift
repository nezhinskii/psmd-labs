import Foundation

protocol GridProtocol {
    var cells: [[CellState]] { get }
    var ships: [Ship] { get }
    
    func placeShips()
    func attack(coordinate: Coordinate) -> AttackResult
    func isGameOver() -> Bool
    func recordShot(coordinate: Coordinate, result: AttackResult)
    func toString() -> String
}

class Grid: GridProtocol {
    private(set) var cells: [[CellState]]
    private(set) var ships: [Ship]
    private let shipSizes = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1]
    
    init() {
        self.cells = Array(repeating: Array(repeating: CellState.empty, count: Coordinate.gridSize), count: Coordinate.gridSize)
        self.ships = []
    }
    
    func placeShips() {
        for size in shipSizes {
            var placed = false
            while !placed {
                let isVertical = Bool.random()
                let x = Int.random(in: 0..<Coordinate.gridSize)
                let y = Int.random(in: 0..<Coordinate.gridSize)
                
                if canPlaceShip(size: size, at: Coordinate(x: x, y: y), isVertical: isVertical) {
                    placeShip(size: size, at: Coordinate(x: x, y: y), isVertical: isVertical)
                    placed = true
                }
            }
        }
    }
    
    private func canPlaceShip(size: Int, at coordinate: Coordinate, isVertical: Bool) -> Bool {
        let x = coordinate.x
        let y = coordinate.y
        
        if (isVertical && y + size > Coordinate.gridSize) || (!isVertical && x + size > Coordinate.gridSize) {
            return false
        }
        
        for i in 0..<size {
            for dx in -1...1 {
                for dy in -1...1 {
                    let nx = x + (isVertical ? 0 : i) + dx
                    let ny = y + (isVertical ? i : 0) + dy
                    if nx >= 0, nx < Coordinate.gridSize, ny >= 0, ny < Coordinate.gridSize {
                        if cells[ny][nx] != .empty {
                            return false
                        }
                    }
                }
            }
        }
        return true
    }
    
    private func placeShip(size: Int, at coordinate: Coordinate, isVertical: Bool) {
        var positions: [Coordinate] = []
        let x = coordinate.x
        let y = coordinate.y
        
        for i in 0..<size {
            let pos = Coordinate(x: x + (isVertical ? 0 : i), y: y + (isVertical ? i : 0))
            cells[pos.y][pos.x] = .ship
            positions.append(pos)
        }
        
        let ship = Ship(size: size, positions: positions)
        ships.append(ship)
    }
    
    func attack(coordinate: Coordinate) -> AttackResult {
        guard coordinate.x >= 0, coordinate.x < Coordinate.gridSize,
              coordinate.y >= 0, coordinate.y < Coordinate.gridSize else {
            return .miss
        }
        
        switch cells[coordinate.y][coordinate.x] {
            case .ship:
                cells[coordinate.y][coordinate.x] = .hit
                if let shipIndex = ships.firstIndex(where: { $0.positions.contains(coordinate) }) {
                    ships[shipIndex].hit(coordinate: coordinate)
                    return ships[shipIndex].isSunk ? .sunk : .hit
                }
                return .hit
            case .empty:
                cells[coordinate.y][coordinate.x] = .miss
                return .miss
            case .hit, .miss:
                return .miss
        }
    }
    
    func isGameOver() -> Bool {
        return ships.allSatisfy { $0.isSunk }
    }

    func recordShot(coordinate: Coordinate, result: AttackResult) {
        guard coordinate.x >= 0, coordinate.x < Coordinate.gridSize,
              coordinate.y >= 0, coordinate.y < Coordinate.gridSize else {
            return
        }
        
        if result == .miss {
            cells[coordinate.y][coordinate.x] = .miss
        } else if result == .hit {
            cells[coordinate.y][coordinate.x] = .hit
        } else if result == .sunk {
            cells[coordinate.y][coordinate.x] = .ship
            for (dx, dy) in [(0, 1), (0, -1), (1, 0), (-1, 0)] {
                var i = 1
                while true{
                    let nx = dx * i + coordinate.x
                    let ny = dy * i + coordinate.y
                    if nx >= Coordinate.gridSize || nx < 0 || ny >= Coordinate.gridSize || ny < 0{
                        break
                    }
                    if cells[ny][nx] == .hit{
                        cells[ny][nx] = .ship
                    } else {
                        break
                    }
                    i += 1
                }
            }

        }
    }

    func toString() -> String {
        var result = "  " + Coordinate.letters.map { String($0) }.joined(separator: " ") + "\n"
        
        for rowIndex in 0..<Coordinate.gridSize {
            result += String(format: "%2d ", rowIndex + 1)
            let row = cells[rowIndex].map { cell in
                switch cell {
                    case .empty: return "."
                    case .ship: return "S"
                    case .hit: return "H"
                    case .miss: return "M"
                }
            }
            result += row.joined(separator: " ") + "\n"
        }
        
        return result
    }
}