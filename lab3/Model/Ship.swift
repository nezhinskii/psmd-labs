protocol ShipProtocol {
    var size: Int { get }
    var positions: [Coordinate] { get }
    var isSunk: Bool { get }
    
    mutating func hit(coordinate: Coordinate)
}

struct Ship: ShipProtocol, Equatable {
    let size: Int
    let positions: [Coordinate]
    private var hits: Set<Coordinate>
    
    var isSunk: Bool {
        return hits.count == size
    }
    
    init(size: Int, positions: [Coordinate]) {
        guard size > 0, positions.count == size else {
            fatalError("Invalid ship: size \(size), positions \(positions)")
        }
        self.size = size
        self.positions = positions
        self.hits = []
    }
    
    mutating func hit(coordinate: Coordinate) {
        if positions.contains(coordinate) {
            hits.insert(coordinate)
        }
    }
}