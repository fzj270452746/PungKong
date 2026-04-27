import SpriteKit

protocol GameSceneBridge: AnyObject {
    func gameSceneDidRequestQuit()
    func gameSceneDidRequestShop()
}

final class GameScene: SKScene {
    weak var bridge: GameSceneBridge?
    private var codexCursor = 0
    private var conductor: VellumGameConductor!

    private let auroraBackdrop = SKSpriteNode(color: .black, size: .zero)
    private let topBand = SKNode()
    private let boardBand = SKNode()
    private let footBand = SKNode()
    private let topPlate = SKShapeNode()
    private let footPlate = SKShapeNode()

    private let stageGlyph = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let objectiveGlyph = SKLabelNode(fontNamed: "AvenirNext-Medium")
    private let scoreGlyph = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let coinGlyph = SKLabelNode(fontNamed: "AvenirNext-Bold")
    private let burstGlyph = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
    private let comboGlyph = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
    private let homeButton = MyriadGlyphButton(sig: "sigil-home", text: "HOME", size: CGSize(width: 84, height: 36), tint: SKColor(red: 0.14, green: 0.46, blue: 0.90, alpha: 1))
    private let rankButton = MyriadGlyphButton(sig: "sigil-rank", text: "RANK", size: CGSize(width: 84, height: 36), tint: SKColor(red: 0.80, green: 0.30, blue: 0.25, alpha: 1))
    private let shopButton = MyriadGlyphButton(sig: "sigil-shop", text: "BOMBS", size: CGSize(width: 84, height: 36), tint: SKColor(red: 0.38, green: 0.69, blue: 0.26, alpha: 1))
    private let resetButton = MyriadGlyphButton(sig: "sigil-reset", text: "RESET", size: CGSize(width: 84, height: 36), tint: SKColor(red: 0.58, green: 0.22, blue: 0.76, alpha: 1))

    private var runeNodes: [Int: SKNode] = [:]
    private var panelNode: SeraphicPanelNode?

    private var cellExtent: CGFloat = 44
    private var boardOrigin: CGPoint = .zero

    init(size: CGSize, level: Int) {
        super.init(size: size)
        codexCursor = min(max(level, 0), NebulaCampaignAtlas.allCodices.count - 1)
    }

    required init?(coder aDecoder: NSCoder) {
        nil
    }

    override func didMove(to view: SKView) {
        scaleMode = .resizeFill
        anchorPoint = CGPoint(x: 0.5, y: 0.5)

        conductor = VellumGameConductor(codex: NebulaCampaignAtlas.allCodices[codexCursor])

        orchestrateScene()
        rekindleBoardVisuals()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        guard conductor != nil else { return }
        relayoutScene()
    }

    private func orchestrateScene() {
        removeAllChildren()
        runeNodes.removeAll()

        auroraBackdrop.size = size
        auroraBackdrop.zPosition = -100
        auroraBackdrop.colorBlendFactor = 1
        auroraBackdrop.color = SKColor(red: 0.08, green: 0.07, blue: 0.14, alpha: 1)
        addChild(auroraBackdrop)

        addChild(topBand)
        addChild(boardBand)
        addChild(footBand)

        forgeTopBand()
        forgeFootBand()
        relayoutScene()
    }

    private func forgeTopBand() {
        topBand.removeAllChildren()

        topPlate.path = CGPath(roundedRect: CGRect(x: -170, y: -34, width: 340, height: 122), cornerWidth: 18, cornerHeight: 18, transform: nil)
        topPlate.fillColor = SKColor(red: 0.10, green: 0.13, blue: 0.22, alpha: 0.86)
        topPlate.strokeColor = SKColor.white.withAlphaComponent(0.15)
        topPlate.lineWidth = 1.5
        topBand.addChild(topPlate)

        stageGlyph.horizontalAlignmentMode = .left
        stageGlyph.fontColor = SKColor(red: 0.85, green: 0.90, blue: 1.00, alpha: 1)
        stageGlyph.fontSize = 16
        topBand.addChild(stageGlyph)

        objectiveGlyph.horizontalAlignmentMode = .left
        objectiveGlyph.fontColor = SKColor(red: 0.70, green: 0.96, blue: 0.77, alpha: 1)
        objectiveGlyph.fontSize = 13
        topBand.addChild(objectiveGlyph)

        scoreGlyph.horizontalAlignmentMode = .left
        scoreGlyph.fontColor = SKColor(red: 1.00, green: 0.90, blue: 0.45, alpha: 1)
        scoreGlyph.fontSize = 24
        topBand.addChild(scoreGlyph)

        coinGlyph.horizontalAlignmentMode = .left
        coinGlyph.fontColor = SKColor(red: 0.55, green: 0.95, blue: 0.68, alpha: 1)
        coinGlyph.fontSize = 18
        topBand.addChild(coinGlyph)

        burstGlyph.horizontalAlignmentMode = .right
        burstGlyph.fontColor = SKColor(red: 0.77, green: 0.83, blue: 1.00, alpha: 1)
        burstGlyph.fontSize = 18
        topBand.addChild(burstGlyph)

        comboGlyph.horizontalAlignmentMode = .center
        comboGlyph.fontColor = SKColor(red: 0.98, green: 0.75, blue: 0.91, alpha: 1)
        comboGlyph.fontSize = 18
        comboGlyph.alpha = 0.0001
        topBand.addChild(comboGlyph)

        topBand.addChild(homeButton)
        topBand.addChild(rankButton)
        topBand.addChild(shopButton)
        topBand.addChild(resetButton)
    }

    private func forgeFootBand() {
        footBand.removeAllChildren()

        footPlate.path = CGPath(roundedRect: CGRect(x: -156, y: -88, width: 312, height: 178), cornerWidth: 18, cornerHeight: 18, transform: nil)
        footPlate.fillColor = SKColor(red: 0.10, green: 0.13, blue: 0.23, alpha: 0.84)
        footPlate.strokeColor = SKColor.white.withAlphaComponent(0.14)
        footPlate.lineWidth = 1.5
        footBand.addChild(footPlate)

        let title = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        title.text = "Current Bomb"
        title.fontSize = 16
        title.fontColor = SKColor(red: 0.92, green: 0.92, blue: 0.96, alpha: 0.9)
        title.position = CGPoint(x: 0, y: 40)
        footBand.addChild(title)

        let bomb = SKSpriteNode(imageNamed: conductor.selectedBombTier.atlasKey)
        bomb.name = "glyph-current-bomb"
        bomb.size = CGSize(width: 88, height: 88)
        bomb.position = CGPoint(x: 0, y: -10)
        bomb.alpha = 0.95
        footBand.addChild(bomb)

        let bombName = SKLabelNode(fontNamed: "AvenirNext-Bold")
        bombName.name = "glyph-current-bomb-name"
        bombName.text = conductor.selectedBombTier.epithet + String(format: "  +%.0f%%", conductor.selectedBombTier.auricSurge * 100)
        bombName.fontSize = 15
        bombName.fontColor = SKColor(red: 0.96, green: 0.84, blue: 0.58, alpha: 1)
        bombName.position = CGPoint(x: 0, y: -66)
        footBand.addChild(bombName)
    }

    private func relayoutScene() {
        guard size.width > 0, size.height > 0 else { return }

        auroraBackdrop.size = size
        let viewSafeTop = view?.safeAreaInsets.top ?? 0
        let windowSafeTop = view?.window?.safeAreaInsets.top ?? 0
        let safeTop = max(viewSafeTop, windowSafeTop)
        let effectiveTopInset = safeTop > 0 ? safeTop : 44
        let insetB = max(view?.safeAreaInsets.bottom ?? 0, view?.window?.safeAreaInsets.bottom ?? 0) + 16

        let hudWidth = min(size.width * 0.95, 520)
        // Top plate local top is +88; keep it below dynamic-island/safe-area with extra cushion.
        let topBandY = size.height * 0.5 - effectiveTopInset - 104
        topBand.position = CGPoint(x: 0, y: topBandY)
        topPlate.path = CGPath(roundedRect: CGRect(x: -hudWidth / 2, y: -34, width: hudWidth, height: 122), cornerWidth: 18, cornerHeight: 18, transform: nil)

        let leftEdge = -hudWidth / 2 + 16
        let rightEdge = hudWidth / 2 - 14
        stageGlyph.position = CGPoint(x: leftEdge, y: 80)
        objectiveGlyph.position = CGPoint(x: leftEdge, y: 63)
        scoreGlyph.position = CGPoint(x: leftEdge, y: 38)
        coinGlyph.position = CGPoint(x: leftEdge, y: 14)
        burstGlyph.position = CGPoint(x: rightEdge, y: 21)
        comboGlyph.position = CGPoint(x: 0, y: 6)

        let buttons = [homeButton, rankButton, shopButton, resetButton]
        let buttonWidth: CGFloat = 84
        let buttonPadding: CGFloat = 10
        let buttonBandWidth = hudWidth - buttonPadding * 2
        let step = (buttonBandWidth - buttonWidth) / CGFloat(max(buttons.count - 1, 1))
        let startX = -buttonBandWidth / 2 + buttonWidth / 2
        for (idx, button) in buttons.enumerated() {
            let x = startX + step * CGFloat(idx)
            button.position = CGPoint(x: x, y: -15)
        }

        let footWidth = min(size.width * 0.90, 360)
        footBand.position = CGPoint(x: 0, y: -size.height * 0.5 + insetB + 88)
        footPlate.path = CGPath(roundedRect: CGRect(x: -footWidth / 2, y: -88, width: footWidth, height: 178), cornerWidth: 18, cornerHeight: 18, transform: nil)
        paintBoard()
    }

    private func paintBoard() {
        guard let conductor else { return }
        boardBand.removeAllChildren()
        runeNodes.removeAll()

        let codex = conductor.codex
        let topBoardLimit = topBand.position.y - 98
        let bottomBoardLimit = footBand.position.y + 110
        let availW = size.width * 0.90
        let availH = max(150, topBoardLimit - bottomBoardLimit)
        cellExtent = min(availW / CGFloat(codex.spanX), availH / CGFloat(codex.spanY))

        let boardW = CGFloat(codex.spanX) * cellExtent
        let boardH = CGFloat(codex.spanY) * cellExtent
        boardOrigin = CGPoint(x: -boardW / 2, y: boardH / 2)

        let halo = SKShapeNode(rectOf: CGSize(width: boardW + 20, height: boardH + 20), cornerRadius: 22)
        halo.fillColor = SKColor(red: 0.09, green: 0.11, blue: 0.21, alpha: 0.80)
        halo.strokeColor = SKColor.white.withAlphaComponent(0.15)
        halo.lineWidth = 2
        boardBand.addChild(halo)

        for y in 0..<codex.spanY {
            for x in 0..<codex.spanX {
                let idx = codex.glyphIndex(x, y)
                let pos = pointForCell(x: x, y: y)
                let tileSlot = SKShapeNode(rectOf: CGSize(width: cellExtent - 4, height: cellExtent - 4), cornerRadius: 8)
                tileSlot.position = pos
                tileSlot.fillColor = codex.awakenCells.contains(idx)
                    ? SKColor(red: 0.18, green: 0.21, blue: 0.33, alpha: 0.95)
                    : SKColor(red: 0.10, green: 0.10, blue: 0.12, alpha: 0.65)
                tileSlot.strokeColor = codex.awakenCells.contains(idx)
                    ? SKColor.white.withAlphaComponent(0.18)
                    : SKColor.clear
                tileSlot.lineWidth = 1.5
                boardBand.addChild(tileSlot)

                guard codex.awakenCells.contains(idx), let sigil = conductor.sigilBoard[idx] else { continue }

                let node = SKNode()
                node.name = "rune-\(idx)"
                node.position = pos

                let sprite = SKSpriteNode(imageNamed: sigil.atlasKey)
                sprite.size = CGSize(width: cellExtent - 10, height: cellExtent - 10)
                sprite.name = "sprite"
                node.addChild(sprite)

                boardBand.addChild(node)
                runeNodes[idx] = node
            }
        }

        let boardCenterY = (topBoardLimit + bottomBoardLimit) / 2
        boardBand.position = CGPoint(x: 0, y: boardCenterY)
        refreshHud()
    }

    private func pointForCell(x: Int, y: Int) -> CGPoint {
        CGPoint(
            x: boardOrigin.x + CGFloat(x) * cellExtent + cellExtent * 0.5,
            y: boardOrigin.y - CGFloat(y) * cellExtent - cellExtent * 0.5
        )
    }

    private func refreshHud() {
        stageGlyph.text = "Chronicle \(conductor.codex.chronicleID)"
        objectiveGlyph.text = "Objective: clear all tiles in \(conductor.minimalBursts) bursts for max bonus"
        scoreGlyph.text = "Score  \(conductor.pyreScore)"
        coinGlyph.text = "Coins  \(conductor.auricCoins)"
        burstGlyph.text = "Bursts \(conductor.burstCount)/Min \(conductor.minimalBursts)"

        if let bomb = footBand.childNode(withName: "glyph-current-bomb") as? SKSpriteNode {
            bomb.texture = SKTexture(imageNamed: conductor.selectedBombTier.atlasKey)
        }
        if let bombName = footBand.childNode(withName: "glyph-current-bomb-name") as? SKLabelNode {
            bombName.text = conductor.selectedBombTier.epithet + String(format: "  +%.0f%%", conductor.selectedBombTier.auricSurge * 100)
        }
    }

    private func rekindleBoardVisuals() {
        paintBoard()
        let shimmer = SKShapeNode(rectOf: size)
        shimmer.fillColor = SKColor(red: 0.28, green: 0.72, blue: 1.00, alpha: 0.16)
        shimmer.strokeColor = .clear
        shimmer.zPosition = 300
        addChild(shimmer)
        shimmer.run(.sequence([.fadeOut(withDuration: 0.25), .removeFromParent()]))
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let pos = touch.location(in: self)
        let picked = nodes(at: pos)

        if let hit = picked.compactMap({ $0 as? MyriadGlyphButton }).first {
            hit.invokePulse()
            routeSigilAction(hit.sig)
            return
        }

        if let runeNode = picked.first(where: { $0.name?.starts(with: "rune-") == true }),
           let token = runeNode.name?.replacingOccurrences(of: "rune-", with: ""),
           let idx = Int(token) {
            detonate(at: idx)
            return
        }

        if let panel = panelNode, picked.contains(where: { $0 == panel }) {
            concealPanel()
        }
    }

    private func routeSigilAction(_ sig: String) {
        switch sig {
        case "sigil-home":
            bridge?.gameSceneDidRequestQuit()
        case "sigil-rank": evokeLadderPanel()
        case "sigil-shop":
            if let bridge {
                bridge.gameSceneDidRequestShop()
            } else {
                evokeBomboriumPanel()
            }
        case "sigil-reset":
            conductor.rekindle(codex: conductor.codex)
            rekindleBoardVisuals()
        default:
            if sig.starts(with: "sigil-level-") {
                let raw = sig.replacingOccurrences(of: "sigil-level-", with: "")
                if let level = Int(raw), level > 0, level <= NebulaCampaignAtlas.allCodices.count {
                    codexCursor = level - 1
                    conductor.rekindle(codex: NebulaCampaignAtlas.allCodices[codexCursor])
                    concealPanel()
                    rekindleBoardVisuals()
                }
            } else if sig.starts(with: "sigil-bomb-select-") {
                let raw = sig.replacingOccurrences(of: "sigil-bomb-select-", with: "")
                if let tier = Int(raw) {
                    conductor.attuneBombTier(tier)
                    refreshHud()
                    concealPanel()
                }
            } else if sig.starts(with: "sigil-bomb-buy-") {
                let raw = sig.replacingOccurrences(of: "sigil-bomb-buy-", with: "")
                if let tier = Int(raw), conductor.procureBombTier(tier) {
                    refreshHud()
                    concealPanel()
                    evokeBomboriumPanel()
                }
            } else if sig == "sigil-dismiss" {
                concealPanel()
            } else if sig == "sigil-next" {
                codexCursor = min(codexCursor + 1, NebulaCampaignAtlas.allCodices.count - 1)
                conductor.rekindle(codex: NebulaCampaignAtlas.allCodices[codexCursor])
                concealPanel()
                rekindleBoardVisuals()
            } else if sig == "sigil-replay" {
                conductor.rekindle(codex: conductor.codex)
                concealPanel()
                rekindleBoardVisuals()
            }
        }
    }

    private func detonate(at idx: Int) {
        guard conductor.sigilBoard[idx] != nil else { return }
        let ledger = conductor.transmuteBlast(at: idx)

        for cell in ledger.runes {
            if let node = runeNodes[cell] {
                runeNodes.removeValue(forKey: cell)
                let vanish = SKAction.group([
                    .fadeOut(withDuration: 0.16),
                    .scale(to: 1.25, duration: 0.16)
                ])
                node.run(.sequence([vanish, .removeFromParent()]))
            }
        }

        spawnBombFlare(at: idx)
        revealComboFeed(ledger.outcome)
        refreshHud()

        if ledger.exhausted {
            evokeVictoryPanel(gainedCoins: ledger.gainedCoins)
        }
    }

    private func spawnBombFlare(at idx: Int) {
        guard let runeNode = runeNodes[idx] ?? boardBand.childNode(withName: "rune-\(idx)") else { return }

        let flare = SKSpriteNode(imageNamed: conductor.selectedBombTier.atlasKey)
        flare.position = runeNode.position
        flare.size = CGSize(width: cellExtent * 1.2, height: cellExtent * 1.2)
        flare.alpha = 0.95
        flare.zPosition = 120
        boardBand.addChild(flare)

        let burst = SKShapeNode(circleOfRadius: cellExtent * 0.45)
        burst.position = runeNode.position
        burst.fillColor = SKColor(red: 1.0, green: 0.83, blue: 0.25, alpha: 0.3)
        burst.strokeColor = SKColor(red: 1.0, green: 0.92, blue: 0.65, alpha: 0.8)
        burst.lineWidth = 2
        burst.zPosition = 119
        boardBand.addChild(burst)

        flare.run(.sequence([
            .group([.scale(to: 1.9, duration: 0.18), .fadeOut(withDuration: 0.18)]),
            .removeFromParent()
        ]))
        burst.run(.sequence([
            .group([.scale(to: 2.2, duration: 0.20), .fadeOut(withDuration: 0.20)]),
            .removeFromParent()
        ]))
    }

    private func revealComboFeed(_ outcome: RiftBlastOutcome) {
        let verseText = outcome.pulses
            .filter { $0.verse != .ember }
            .map { $0.verse.badge }
            .prefix(3)
            .joined(separator: " + ")

        comboGlyph.text = verseText.isEmpty ? "Clean Blast +\(outcome.rawScore)" : "\(verseText)  +\(outcome.rawScore)"
        comboGlyph.removeAllActions()
        comboGlyph.alpha = 1
        comboGlyph.setScale(0.86)
        comboGlyph.run(.sequence([
            .group([.fadeAlpha(to: 1, duration: 0.06), .scale(to: 1.0, duration: 0.06)]),
            .wait(forDuration: 0.7),
            .fadeOut(withDuration: 0.3)
        ]))
    }

    private func evokePanel(title: String) -> SeraphicPanelNode {
        concealPanel(immediate: true)
        let panel = SeraphicPanelNode(title: title, frameSize: size)
        panel.name = "panel-root"
        addChild(panel)
        panel.unfurl()
        panelNode = panel
        return panel
    }

    private func concealPanel(immediate: Bool = false) {
        guard let panel = panelNode else { return }
        panelNode = nil
        if immediate {
            panel.removeFromParent()
            return
        }
        panel.furl { panel.removeFromParent() }
    }

    private func evokeLevelPanel() {
        let panel = evokePanel(title: "Stage Nexus")
        var x: CGFloat = 0
        var y: CGFloat = 0
        let columns = 6

        for idx in 0..<NebulaCampaignAtlas.allCodices.count {
            let level = idx + 1
            let btn = MyriadGlyphButton(
                sig: "sigil-level-\(level)",
                text: "\(level)",
                size: CGSize(width: 58, height: 46),
                tint: codexCursor == idx
                    ? SKColor(red: 0.20, green: 0.67, blue: 0.95, alpha: 1)
                    : SKColor(red: 0.26, green: 0.30, blue: 0.46, alpha: 1)
            )
            btn.position = CGPoint(x: x * 66, y: -y * 56)
            panel.payloadRoot.addChild(btn)

            if (idx + 1) % columns == 0 {
                x = 0
                y += 1
            } else {
                x += 1
            }
        }

        let close = MyriadGlyphButton(sig: "sigil-dismiss", text: "CLOSE", size: CGSize(width: 140, height: 44), tint: SKColor(red: 0.74, green: 0.33, blue: 0.43, alpha: 1))
        close.position = CGPoint(x: 150, y: -278)
        panel.payloadRoot.addChild(close)
    }

    private func evokeLadderPanel() {
        let panel = evokePanel(title: "Rank Ledger")
        let scores = conductor.ladderScores()
        let safeScores = scores.isEmpty ? [0] : Array(scores.prefix(10))

        for (idx, score) in safeScores.enumerated() {
            let label = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
            label.horizontalAlignmentMode = .left
            label.text = String(format: "%02d.   %d", idx + 1, score)
            label.fontSize = 22
            label.fontColor = idx == 0
                ? SKColor(red: 1.0, green: 0.86, blue: 0.35, alpha: 1)
                : SKColor(red: 0.84, green: 0.88, blue: 0.97, alpha: 1)
            label.position = CGPoint(x: 20, y: -CGFloat(idx) * 34)
            panel.payloadRoot.addChild(label)
        }

        let close = MyriadGlyphButton(sig: "sigil-dismiss", text: "CLOSE", size: CGSize(width: 140, height: 44), tint: SKColor(red: 0.74, green: 0.33, blue: 0.43, alpha: 1))
        close.position = CGPoint(x: 150, y: -278)
        panel.payloadRoot.addChild(close)
    }

    private func evokeBomboriumPanel() {
        let panel = evokePanel(title: "Bomborium")
        let unlocked = conductor.unlockedBombTier

        for (idx, tier) in NebulaCampaignAtlas.allBombTiers.enumerated() {
            let rowY = -CGFloat(idx) * 68

            let icon = SKSpriteNode(imageNamed: tier.atlasKey)
            icon.size = CGSize(width: 48, height: 48)
            icon.position = CGPoint(x: 16, y: rowY)
            panel.payloadRoot.addChild(icon)

            let name = SKLabelNode(fontNamed: "AvenirNext-Bold")
            name.horizontalAlignmentMode = .left
            name.text = tier.epithet + String(format: "  +%.0f%%", tier.auricSurge * 100)
            name.fontSize = 14
            name.fontColor = .white
            name.position = CGPoint(x: 48, y: rowY + 10)
            panel.payloadRoot.addChild(name)

            let cost = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
            cost.horizontalAlignmentMode = .left
            cost.text = tier.tariffCoins == 0 ? "Default" : "Cost: \(tier.tariffCoins)"
            cost.fontSize = 13
            cost.fontColor = SKColor(red: 0.60, green: 0.96, blue: 0.66, alpha: 1)
            cost.position = CGPoint(x: 48, y: rowY - 12)
            panel.payloadRoot.addChild(cost)

            let buttonSig: String
            let buttonText: String
            let tint: SKColor

            if tier.id <= unlocked {
                buttonSig = "sigil-bomb-select-\(tier.id)"
                buttonText = conductor.selectedBombTier.id == tier.id ? "EQUIPPED" : "EQUIP"
                tint = conductor.selectedBombTier.id == tier.id
                    ? SKColor(red: 0.16, green: 0.71, blue: 0.53, alpha: 1)
                    : SKColor(red: 0.21, green: 0.42, blue: 0.86, alpha: 1)
            } else if tier.id == unlocked + 1 {
                buttonSig = "sigil-bomb-buy-\(tier.id)"
                buttonText = "BUY"
                tint = SKColor(red: 0.84, green: 0.46, blue: 0.16, alpha: 1)
            } else {
                buttonSig = "sigil-dismiss"
                buttonText = "LOCKED"
                tint = SKColor(red: 0.38, green: 0.38, blue: 0.44, alpha: 1)
            }

            let button = MyriadGlyphButton(sig: buttonSig, text: buttonText, size: CGSize(width: 94, height: 40), tint: tint)
            button.position = CGPoint(x: 286, y: rowY)
            panel.payloadRoot.addChild(button)
        }

        let close = MyriadGlyphButton(sig: "sigil-dismiss", text: "CLOSE", size: CGSize(width: 140, height: 44), tint: SKColor(red: 0.74, green: 0.33, blue: 0.43, alpha: 1))
        close.position = CGPoint(x: 150, y: -478)
        panel.payloadRoot.addChild(close)
    }

    private func evokeVictoryPanel(gainedCoins: Int) {
        let panel = evokePanel(title: "Stage Cleared")
        let panelWidth = size.width * 0.82
        let payloadUsableWidth = panelWidth * 0.90

        let core = SKLabelNode(fontNamed: "AvenirNext-Bold")
        core.horizontalAlignmentMode = .left
        core.text = "Final Score: \(conductor.pyreScore)"
        core.fontSize = 28
        core.position = CGPoint(x: 20, y: -20)
        core.fontColor = SKColor(red: 1.0, green: 0.90, blue: 0.45, alpha: 1)
        panel.payloadRoot.addChild(core)

        let bursts = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        bursts.horizontalAlignmentMode = .left
        bursts.text = "Bursts Used: \(conductor.burstCount)  (Min \(conductor.minimalBursts))"
        bursts.fontSize = 20
        bursts.position = CGPoint(x: 20, y: -64)
        bursts.fontColor = SKColor(red: 0.80, green: 0.90, blue: 1.0, alpha: 1)
        panel.payloadRoot.addChild(bursts)

        let coins = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        coins.horizontalAlignmentMode = .left
        coins.text = "Coins Earned: +\(gainedCoins)"
        coins.fontSize = 21
        coins.position = CGPoint(x: 20, y: -100)
        coins.fontColor = SKColor(red: 0.62, green: 0.96, blue: 0.64, alpha: 1)
        panel.payloadRoot.addChild(coins)

        let horizontalMargin: CGFloat = 14
        let interButtonGap: CGFloat = 12
        let buttonWidth = min(136, max(102, (payloadUsableWidth - horizontalMargin * 2 - interButtonGap) / 2))
        let replayX = horizontalMargin + buttonWidth / 2
        let nextX = replayX + buttonWidth + interButtonGap

        let replay = MyriadGlyphButton(sig: "sigil-replay", text: "REPLAY", size: CGSize(width: buttonWidth, height: 44), tint: SKColor(red: 0.23, green: 0.50, blue: 0.86, alpha: 1))
        replay.position = CGPoint(x: replayX, y: -180)
        panel.payloadRoot.addChild(replay)

        let next = MyriadGlyphButton(sig: "sigil-next", text: "NEXT", size: CGSize(width: buttonWidth, height: 44), tint: SKColor(red: 0.24, green: 0.72, blue: 0.42, alpha: 1))
        next.position = CGPoint(x: nextX, y: -180)
        panel.payloadRoot.addChild(next)
    }
}

typealias AureolinPlayfieldBridge = GameSceneBridge
typealias AureolinPlayfieldScene = GameScene
