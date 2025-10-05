import Foundation

struct Coordinate: Hashable {
    let x: Int
    let y: Int
    
    static let gridSize = 10
    static let letters = "ABCDEFGHIJ"
    
    init?(string: String) {
        guard string.count >= 2 else { return nil }
        let letter = Character(string.prefix(1).uppercased())
        let numberString = string.dropFirst()
        
        guard let letterIndex = Coordinate.letters.firstIndex(of: letter) else { return nil }
        let intLetterIndex = Coordinate.letters.distance(from: Coordinate.letters.startIndex, to: letterIndex)
        guard intLetterIndex <= Coordinate.gridSize else { return nil }
        
        guard let number = Int(numberString), number >= 1, number <= Coordinate.gridSize else { return nil }
        
        self.x = intLetterIndex
        self.y = number - 1
    }
    
    init(x: Int, y: Int) {
        guard x >= 0, x < Coordinate.gridSize, y >= 0, y < Coordinate.gridSize else {
            fatalError("Invalid coordinates: (\(x), \(y))")
        }
        self.x = x
        self.y = y
    }
    
    func toString() -> String {
        let letter = Coordinate.letters[Coordinate.letters.index(Coordinate.letters.startIndex, offsetBy: x)]
        return "\(letter)\(y + 1)"
    }
}