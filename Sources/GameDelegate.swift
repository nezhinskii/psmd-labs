protocol GameDelegate {
    func didStartGame()
    func didAttack(player: String, coordinate: String, result: AttackResult)
    func didEndGame(winner: String)
}

class GameLogger: GameDelegate {
    func didStartGame() {
        print("Started a new game of Battleship")
        print("========")
    }
    
    func didAttack(player: String, coordinate: String, result: AttackResult) {
        print("\(player) attacks \(coordinate): \(result.title)")
    }
    
    func didEndGame(winner: String) {
        print("\(winner) wins!")
    }
}