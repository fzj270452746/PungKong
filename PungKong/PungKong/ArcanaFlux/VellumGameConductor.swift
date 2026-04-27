import Foundation

final class VellumGameConductor {
    private let vault = ParallaxVault()

    private(set) var codex: LatticeCodex
    private(set) var sigilBoard: [Int: QuoinTileSigil]
    private(set) var pyreScore: Int = 0
    private(set) var burstCount: Int = 0
    private(set) var minimalBursts: Int

    init(codex: LatticeCodex) {
        self.codex = codex
        self.sigilBoard = ObeliskDeckForge.weaveBoard(for: codex)
        self.minimalBursts = TessellaBlastOracle.calcMinimalBursts(for: codex)
    }

    var auricCoins: Int { vault.auricCoins }
    var selectedBombTier: EtherBombTier {
        let seek = vault.selectedBombAegis
        return NebulaCampaignAtlas.allBombTiers.first(where: { $0.id == seek }) ?? NebulaCampaignAtlas.allBombTiers[0]
    }

    var unlockedBombTier: Int { vault.unlockedBombAegis }

    func rekindle(codex nextCodex: LatticeCodex) {
        codex = nextCodex
        sigilBoard = ObeliskDeckForge.weaveBoard(for: nextCodex)
        pyreScore = 0
        burstCount = 0
        minimalBursts = TessellaBlastOracle.calcMinimalBursts(for: nextCodex)
    }

    func transmuteBlast(at centerCell: Int) -> (runes: Set<Int>, outcome: RiftBlastOutcome, gainedCoins: Int, exhausted: Bool) {
        let runes = TessellaBlastOracle.blastArea(around: centerCell, codex: codex)
        let sigils = runes.compactMap { sigilBoard[$0] }
        let outcome = MnemosyneScoreArbiter.adjudicateBlast(sigils: sigils)

        runes.forEach { sigilBoard.removeValue(forKey: $0) }
        burstCount += 1

        let bombSurge = selectedBombTier.auricSurge
        let surged = Int((Double(outcome.rawScore) * (1.0 + bombSurge)).rounded())
        pyreScore += surged

        let exhausted = sigilBoard.isEmpty
        let gainedCoins: Int

        if exhausted {
            let final = finalizeStageScore(raw: pyreScore)
            pyreScore = final
            gainedCoins = max(0, final / 100)
            vault.auricCoins += gainedCoins
            vault.appendLadderScore(level: codex.chronicleID, score: final)
        } else {
            gainedCoins = 0
        }

        return (runes, outcome, gainedCoins, exhausted)
    }

    func ladderScores() -> [Int] {
        vault.ladderScores(level: codex.chronicleID)
    }

    func procureBombTier(_ tierID: Int) -> Bool {
        guard let tier = NebulaCampaignAtlas.allBombTiers.first(where: { $0.id == tierID }) else { return false }
        guard tierID == vault.unlockedBombAegis + 1 else { return false }
        guard vault.auricCoins >= tier.tariffCoins else { return false }

        vault.auricCoins -= tier.tariffCoins
        vault.unlockedBombAegis = tierID
        vault.selectedBombAegis = tierID
        return true
    }

    func attuneBombTier(_ tierID: Int) {
        guard tierID <= vault.unlockedBombAegis else { return }
        vault.selectedBombAegis = tierID
    }

    private func finalizeStageScore(raw: Int) -> Int {
        let zeal: Double
        if burstCount <= minimalBursts {
            zeal = 0.20
        } else if burstCount <= minimalBursts + 3 {
            zeal = 0.10
        } else if burstCount <= minimalBursts + 5 {
            zeal = 0.05
        } else {
            zeal = 0.0
        }
        return Int((Double(raw) * (1.0 + zeal)).rounded())
    }
}
