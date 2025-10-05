enum AttackResult {
    case miss
    case hit
    case sunk
    
    var title: String {
        switch self {
        case .miss:
            return "Miss"
        case .hit:
            return "Hit"
        case .sunk:
            return "Sunk"
        }
    }
}