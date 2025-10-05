import Foundation

protocol PlayerProtocol {
    var name: String { get }
    var grid: Grid { get }
    var shotsGrid: Grid { get }
    
    func makeMove(opponentGrid: Grid) -> (Coordinate, AttackResult)
}

class HumanPlayer: PlayerProtocol {
    let name: String
    let grid: Grid
    let shotsGrid: Grid
    
    init(name: String) {
        self.name = name
        self.grid = Grid()
        self.shotsGrid = Grid()
        self.grid.placeShips()
    }
    
    func makeMove(opponentGrid: Grid) -> (Coordinate, AttackResult) {
        while true {
            // print("OP grid: \n \(opponentGrid.toString())")
            print("Your grid: \n \(grid.toString())")
            print("Your shots: \n \(shotsGrid.toString())")
            print("Enter coordinate (e.g., B3):")
            guard let input = readLine(), let coordinate = Coordinate(string: input) else {
                print("Invalid coordinate. Try again (e.g., B3).")
                continue
            }
            
            let result: AttackResult = opponentGrid.attack(coordinate: coordinate)
            shotsGrid.recordShot(coordinate: coordinate, result: result)
            return (coordinate, result)
        }
    }
}

class ComputerPlayer: PlayerProtocol {
    let name: String
    let grid: Grid
    let shotsGrid: Grid
    private var availableMoves: Set<Coordinate>
    
    init(name: String) {
        self.name = name
        self.grid = Grid()
        self.shotsGrid = Grid()
        self.grid.placeShips()
        self.availableMoves = Set(
            (0..<Coordinate.gridSize).flatMap { 
                x in (0..<Coordinate.gridSize).map { y in Coordinate(x: x, y: y) }
            }
        )
    }
    
    func makeMove(opponentGrid: Grid) -> (Coordinate, AttackResult) {
        guard let coordinate = availableMoves.randomElement() else {
            fatalError("No available moves")
        }
        availableMoves.remove(coordinate)
        
        let result = opponentGrid.attack(coordinate: coordinate)
        shotsGrid.recordShot(coordinate: coordinate, result: result)
        return (coordinate, result)
    }
}