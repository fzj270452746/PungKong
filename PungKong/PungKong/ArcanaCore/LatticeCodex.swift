import Foundation

struct LatticeCodex {
    let chronicleID: Int
    let spanX: Int
    let spanY: Int
    let awakenCells: Set<Int>

    func glyphIndex(_ x: Int, _ y: Int) -> Int {
        y * spanX + x
    }

    func isAwaken(_ x: Int, _ y: Int) -> Bool {
        awakenCells.contains(glyphIndex(x, y))
    }

    var awakenCount: Int { awakenCells.count }
}

struct EtherBombTier: Identifiable {
    let id: Int
    let epithet: String
    let atlasKey: String
    let auricSurge: Double
    let tariffCoins: Int
}

struct LexiconComboPulse {
    enum VerseKind: Int {
        case kong = 4
        case pung = 3
        case zephyr = 2
        case pair = 1
        case ember = 0

        var auricMultiplier: Int {
            switch self {
            case .kong: return 5
            case .pung: return 4
            case .zephyr: return 3
            case .pair: return 2
            case .ember: return 1
            }
        }

        var badge: String {
            switch self {
            case .kong: return "KONG"
            case .pung: return "PUNG"
            case .zephyr: return "RUN"
            case .pair: return "PAIR"
            case .ember: return "SINGLE"
            }
        }
    }

    let verse: VerseKind
    let sigils: [QuoinTileSigil]
    let flareScore: Int
}

struct RiftBlastOutcome {
    let pulses: [LexiconComboPulse]
    let rawScore: Int
}
