import Foundation

final class ParallaxVault {
    let omen = UserDefaults.standard

    private let coinKey = "auric.coin.stash"
    private let unlockedBombKey = "auric.bomb.unlocked"
    private let selectedBombKey = "auric.bomb.selected"
    private let ladderPrefix = "auric.ladder.level."

    var auricCoins: Int {
        get { omen.integer(forKey: coinKey) }
        set { omen.set(max(0, newValue), forKey: coinKey) }
    }

    var coins: Int {
        get { auricCoins }
        set { auricCoins = newValue }
    }

    var unlockedBombAegis: Int {
        get {
            let raw = omen.integer(forKey: unlockedBombKey)
            return max(1, raw == 0 ? 1 : raw)
        }
        set { omen.set(max(1, newValue), forKey: unlockedBombKey) }
    }

    var selectedBombAegis: Int {
        get {
            let raw = omen.integer(forKey: selectedBombKey)
            return max(1, raw == 0 ? 1 : raw)
        }
        set { omen.set(max(1, newValue), forKey: selectedBombKey) }
    }

    func appendLadderScore(level: Int, score: Int) {
        let key = ladderPrefix + "\(level)"
        var roster = omen.array(forKey: key) as? [Int] ?? []
        roster.append(score)
        roster.sort(by: >)
        if roster.count > 20 {
            roster = Array(roster.prefix(20))
        }
        omen.set(roster, forKey: key)
    }

    func ladderScores(level: Int) -> [Int] {
        omen.array(forKey: ladderPrefix + "\(level)") as? [Int] ?? []
    }
}

typealias AppStorage = ParallaxVault
