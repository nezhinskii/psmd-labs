// The Swift Programming Language
// https://docs.swift.org/swift-book
let player1 = HumanPlayer(name: "User")
let player2 = ComputerPlayer(name: "Machine")

let logger = GameLogger()
let game = Game(player1: player1, player2: player2, delegate: logger)
game.start(isPlayer1First: true)
