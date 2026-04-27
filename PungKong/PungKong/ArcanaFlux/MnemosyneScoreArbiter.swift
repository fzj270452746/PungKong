import Foundation

enum MnemosyneScoreArbiter {
    static let emberPoint = 5

    static func adjudicateBlast(sigils: [QuoinTileSigil]) -> RiftBlastOutcome {
        var roster = sigils
        var pulses: [LexiconComboPulse] = []

        extractKongAndPung(from: &roster, pulses: &pulses)
        extractZephyr(from: &roster, pulses: &pulses)
        extractPair(from: &roster, pulses: &pulses)

        let embers = roster.map { sigil in
            LexiconComboPulse(verse: .ember, sigils: [sigil], flareScore: emberPoint)
        }
        pulses.append(contentsOf: embers)

        return RiftBlastOutcome(pulses: pulses, rawScore: pulses.reduce(0) { $0 + $1.flareScore })
    }

    private static func extractKongAndPung(from roster: inout [QuoinTileSigil], pulses: inout [LexiconComboPulse]) {
        let buckets = Dictionary(grouping: roster, by: { $0 })
        for key in buckets.keys.sorted(by: { $0.stanzaKey < $1.stanzaKey }) {
            guard var stack = buckets[key] else { continue }
            while stack.count >= 4 {
                let sigils = Array(stack.prefix(4))
                stack.removeFirst(4)
                let score = sigils.count * emberPoint * LexiconComboPulse.VerseKind.kong.auricMultiplier
                pulses.append(LexiconComboPulse(verse: .kong, sigils: sigils, flareScore: score))
                strip(sigils, from: &roster)
            }
            while stack.count >= 3 {
                let sigils = Array(stack.prefix(3))
                stack.removeFirst(3)
                let score = sigils.count * emberPoint * LexiconComboPulse.VerseKind.pung.auricMultiplier
                pulses.append(LexiconComboPulse(verse: .pung, sigils: sigils, flareScore: score))
                strip(sigils, from: &roster)
            }
        }
    }

    private static func extractZephyr(from roster: inout [QuoinTileSigil], pulses: inout [LexiconComboPulse]) {
        let glyphs: [QuoinTileGlyph] = [.cicle, .char, .bamboo]

        for glyph in glyphs {
            var pool = roster.filter { $0.glyph == glyph }.map(\.pip).sorted()
            while pool.count >= 3 {
                var found = false
                for idx in 0..<(pool.count - 2) {
                    let a = pool[idx]
                    let b = pool[idx + 1]
                    let c = pool[idx + 2]
                    if b == a + 1 && c == b + 1 {
                        let sigils = [
                            QuoinTileSigil(glyph: glyph, pip: a),
                            QuoinTileSigil(glyph: glyph, pip: b),
                            QuoinTileSigil(glyph: glyph, pip: c)
                        ]
                        let score = sigils.count * emberPoint * LexiconComboPulse.VerseKind.zephyr.auricMultiplier
                        pulses.append(LexiconComboPulse(verse: .zephyr, sigils: sigils, flareScore: score))
                        strip(sigils, from: &roster)
                        pool.remove(at: idx + 2)
                        pool.remove(at: idx + 1)
                        pool.remove(at: idx)
                        found = true
                        break
                    }
                }
                if !found { break }
            }
        }
    }

    private static func extractPair(from roster: inout [QuoinTileSigil], pulses: inout [LexiconComboPulse]) {
        let buckets = Dictionary(grouping: roster, by: { $0 })
        for key in buckets.keys.sorted(by: { $0.stanzaKey < $1.stanzaKey }) {
            guard var stack = buckets[key] else { continue }
            while stack.count >= 2 {
                let sigils = Array(stack.prefix(2))
                stack.removeFirst(2)
                let score = sigils.count * emberPoint * LexiconComboPulse.VerseKind.pair.auricMultiplier
                pulses.append(LexiconComboPulse(verse: .pair, sigils: sigils, flareScore: score))
                strip(sigils, from: &roster)
            }
        }
    }

    private static func strip(_ sigils: [QuoinTileSigil], from roster: inout [QuoinTileSigil]) {
        for sigil in sigils {
            if let idx = roster.firstIndex(of: sigil) {
                roster.remove(at: idx)
            }
        }
    }
}
