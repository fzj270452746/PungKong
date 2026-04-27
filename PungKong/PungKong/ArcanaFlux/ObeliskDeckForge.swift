import Foundation

enum ObeliskDeckForge {
    static func conjureSigil() -> QuoinTileSigil {
        let specOdds = Int.random(in: 0..<100)
        if specOdds < 16 {
            return QuoinTileSigil(glyph: .spec, pip: Int.random(in: 1...6))
        }

        let triad: [QuoinTileGlyph] = [.cicle, .char, .bamboo]
        return QuoinTileSigil(glyph: triad.randomElement() ?? .cicle, pip: Int.random(in: 1...9))
    }

    static func weaveBoard(for codex: LatticeCodex) -> [Int: QuoinTileSigil] {
        var parchment: [Int: QuoinTileSigil] = [:]
        codex.awakenCells.forEach { parchment[$0] = conjureSigil() }
        return parchment
    }
}
