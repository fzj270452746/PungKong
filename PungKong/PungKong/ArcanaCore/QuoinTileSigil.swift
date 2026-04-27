import Foundation

enum QuoinTileGlyph: String, CaseIterable {
    case cicle
    case char
    case bamboo
    case spec

    var chromaRank: Int {
        switch self {
        case .cicle: return 0
        case .char: return 1
        case .bamboo: return 2
        case .spec: return 3
        }
    }

    var allowsZephyrRun: Bool {
        self != .spec
    }
}

struct QuoinTileSigil: Hashable {
    let glyph: QuoinTileGlyph
    let pip: Int

    var atlasKey: String {
        switch glyph {
        case .cicle: return "pung-cicle-\(pip)"
        case .char: return "pung-char-\(pip)"
        case .bamboo: return "pung-bamboo-\(pip)"
        case .spec: return "pung-spec-\(pip)"
        }
    }

    var stanzaKey: String {
        "\(glyph.rawValue)-\(pip)"
    }
}
