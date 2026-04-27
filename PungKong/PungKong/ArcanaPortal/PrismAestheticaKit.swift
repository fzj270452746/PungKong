import UIKit

enum PrismAestheticaKit {
    static let auroraTop = UIColor(red: 0.08, green: 0.12, blue: 0.24, alpha: 1)
    static let auroraBottom = UIColor(red: 0.17, green: 0.08, blue: 0.30, alpha: 1)
    static let cardFill = UIColor(red: 0.12, green: 0.15, blue: 0.28, alpha: 0.90)
    static let gold = UIColor(red: 1.00, green: 0.86, blue: 0.38, alpha: 1)
    static let mint = UIColor(red: 0.55, green: 0.95, blue: 0.68, alpha: 1)

    static func forgeBackdropLayer(frame: CGRect) -> CAGradientLayer {
        let layer = CAGradientLayer()
        layer.frame = frame
        layer.colors = [auroraTop.cgColor, auroraBottom.cgColor]
        layer.startPoint = CGPoint(x: 0.1, y: 0.0)
        layer.endPoint = CGPoint(x: 0.9, y: 1.0)
        return layer
    }
}

final class PrismMoteButton: UIButton {
    private let tintLayer = CAGradientLayer()

    init(title: String, tintA: UIColor, tintB: UIColor) {
        super.init(frame: .zero)
        layer.cornerRadius = 16
        layer.masksToBounds = true

        tintLayer.colors = [tintA.cgColor, tintB.cgColor]
        tintLayer.startPoint = CGPoint(x: 0, y: 0.5)
        tintLayer.endPoint = CGPoint(x: 1, y: 0.5)
        layer.insertSublayer(tintLayer, at: 0)

        setTitle(title, for: .normal)
        setTitleColor(.white, for: .normal)
        titleLabel?.font = UIFont(name: "AvenirNext-Bold", size: 18) ?? .boldSystemFont(ofSize: 18)
    }

    required init?(coder: NSCoder) { nil }

    override func layoutSubviews() {
        super.layoutSubviews()
        tintLayer.frame = bounds
    }
}

final class NebulaCardView: UIView {
    init() {
        super.init(frame: .zero)
        backgroundColor = PrismAestheticaKit.cardFill
        layer.cornerRadius = 18
        layer.borderColor = UIColor.white.withAlphaComponent(0.18).cgColor
        layer.borderWidth = 1
    }

    required init?(coder: NSCoder) { nil }
}
