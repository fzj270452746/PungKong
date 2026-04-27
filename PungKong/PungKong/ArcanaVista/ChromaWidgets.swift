import SpriteKit

final class MyriadGlyphButton: SKNode {
    let sig: String
    private let slab: SKShapeNode
    private let caption: SKLabelNode

    init(sig: String, text: String, size: CGSize, tint: SKColor) {
        self.sig = sig
        slab = SKShapeNode(rectOf: size, cornerRadius: 16)
        caption = SKLabelNode(fontNamed: "AvenirNext-DemiBold")
        super.init()

        slab.fillColor = tint
        slab.strokeColor = SKColor.white.withAlphaComponent(0.22)
        slab.lineWidth = 2
        slab.glowWidth = 2

        caption.text = text
        caption.fontSize = max(14, size.height * 0.35)
        caption.fontColor = .white
        caption.verticalAlignmentMode = .center
        caption.horizontalAlignmentMode = .center

        addChild(slab)
        addChild(caption)
        isUserInteractionEnabled = false
        name = sig
    }

    required init?(coder: NSCoder) { nil }

    func invokePulse() {
        let pulse = SKAction.sequence([
            .scale(to: 0.93, duration: 0.06),
            .scale(to: 1.0, duration: 0.10)
        ])
        run(pulse)
    }
}

final class SeraphicPanelNode: SKNode {
    private let veil: SKShapeNode
    private let card: SKShapeNode
    private let rim: SKShapeNode
    private let heading: SKLabelNode
    let payloadRoot = SKNode()

    init(title: String, frameSize: CGSize) {
        veil = SKShapeNode(rectOf: frameSize)
        card = SKShapeNode(rectOf: CGSize(width: frameSize.width * 0.82, height: frameSize.height * 0.62), cornerRadius: 24)
        rim = SKShapeNode(rectOf: CGSize(width: frameSize.width * 0.82 + 8, height: frameSize.height * 0.62 + 8), cornerRadius: 26)
        heading = SKLabelNode(fontNamed: "AvenirNext-Bold")
        super.init()

        zPosition = 500
        isUserInteractionEnabled = false

        veil.fillColor = SKColor.black.withAlphaComponent(0.62)
        veil.strokeColor = .clear

        card.fillColor = SKColor(red: 0.08, green: 0.11, blue: 0.19, alpha: 0.98)
        card.strokeColor = SKColor.white.withAlphaComponent(0.20)
        card.lineWidth = 2

        rim.fillColor = SKColor.clear
        rim.strokeColor = SKColor(red: 0.98, green: 0.78, blue: 0.35, alpha: 0.66)
        rim.lineWidth = 1.2
        rim.glowWidth = 4

        heading.text = title
        heading.fontSize = 27
        heading.fontColor = SKColor(red: 0.94, green: 0.93, blue: 0.75, alpha: 1)
        heading.position = CGPoint(x: 0, y: card.frame.height * 0.37)

        payloadRoot.position = CGPoint(x: -card.frame.width * 0.40, y: card.frame.height * 0.25)

        addChild(veil)
        addChild(rim)
        addChild(card)
        addChild(heading)
        addChild(payloadRoot)

        alpha = 0
        setScale(0.92)
    }

    required init?(coder: NSCoder) { nil }

    func unfurl() {
        run(.group([
            .fadeIn(withDuration: 0.18),
            .scale(to: 1.0, duration: 0.18)
        ]))
    }

    func furl(completion: @escaping () -> Void) {
        run(.group([
            .fadeOut(withDuration: 0.15),
            .scale(to: 0.9, duration: 0.15)
        ])) {
            completion()
        }
    }
}
