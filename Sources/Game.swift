import Foundation

enum GameState {
    case setup
    case player1Turn
    case player2Turn
    case gameOver
}

class Game {
    private let player1: PlayerProtocol
    private let player2: PlayerProtocol
    private var currentPlayer: PlayerProtocol?
    private var state: GameState
    private var delegate: GameDelegate?
    
        init(player1: PlayerProtocol, player2: PlayerProtocol, delegate: GameDelegate?) {
        self.player1 = player1
        self.player2 = player2
        self.currentPlayer = nil
        self.state = .setup
        self.delegate = delegate
    }
    
    func start(isPlayer1First: Bool) {
        guard state == .setup else {
            fatalError("Invalid start: game not in setup")
        }
        state = isPlayer1First ? .player1Turn : .player2Turn
        currentPlayer = isPlayer1First ? player1 : player2
        delegate?.didStartGame()
        playTurn()
    }
    
    func playTurn() {
        guard let current = currentPlayer, state == .player1Turn || state == .player2Turn else {
            return
        }
        
        let opponent = (state == .player1Turn) ? player2 : player1
        let (coordinate, result) = current.makeMove(opponentGrid: opponent.grid)
        
        delegate?.didAttack(player: current.name, coordinate: coordinate.toString(), result: result)
        
        if opponent.grid.isGameOver() {
            state = .gameOver
            delegate?.didEndGame(winner: current.name)
        } else {
            if (result == .miss){
                state = (state == .player1Turn) ? .player2Turn : .player1Turn
                currentPlayer = opponent
            }
            playTurn()
        }
    }
}