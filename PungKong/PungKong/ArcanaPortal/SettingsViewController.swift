import UIKit

final class SettingsViewController: UIViewController {
    private var backdropLayer: CAGradientLayer?
    private let vault = ParallaxVault()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        forgeLayout()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backdropLayer?.removeFromSuperlayer()
        let layer = PrismAestheticaKit.forgeBackdropLayer(frame: view.bounds)
        view.layer.insertSublayer(layer, at: 0)
        backdropLayer = layer
    }

    private func forgeLayout() {
        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        title.text = "Settings"
        title.font = UIFont(name: "AvenirNext-Heavy", size: 34) ?? .boldSystemFont(ofSize: 34)
        title.textColor = .white

        let back = PrismMoteButton(title: "Back", tintA: UIColor(red: 0.56, green: 0.26, blue: 0.80, alpha: 1), tintB: UIColor(red: 0.72, green: 0.32, blue: 0.68, alpha: 1))
        back.translatesAutoresizingMaskIntoConstraints = false
        back.addTarget(self, action: #selector(onBack), for: .touchUpInside)

        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.showsVerticalScrollIndicator = false

        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 14

        let card = NebulaCardView()
        card.translatesAutoresizingMaskIntoConstraints = false

        let haptics = UISwitch()
        haptics.translatesAutoresizingMaskIntoConstraints = false
        haptics.onTintColor = UIColor(red: 0.18, green: 0.74, blue: 0.50, alpha: 1)
        haptics.isOn = vault.isHapticsAwakened
        haptics.addTarget(self, action: #selector(onHaptics(_:)), for: .valueChanged)

        let sfx = UISwitch()
        sfx.translatesAutoresizingMaskIntoConstraints = false
        sfx.onTintColor = UIColor(red: 0.18, green: 0.74, blue: 0.50, alpha: 1)
        sfx.isOn = vault.isSfxAwakened
        sfx.addTarget(self, action: #selector(onSfx(_:)), for: .valueChanged)

        let hLabel = label("Haptics")
        let sLabel = label("Sound FX")
        let guideCard = NebulaCardView()
        guideCard.translatesAutoresizingMaskIntoConstraints = false

        let guideTitle = label("How to Play")
        guideTitle.font = UIFont(name: "AvenirNext-Bold", size: 20) ?? .boldSystemFont(ofSize: 20)
        guideTitle.textColor = PrismAestheticaKit.gold

        let guideBody = UILabel()
        guideBody.translatesAutoresizingMaskIntoConstraints = false
        guideBody.numberOfLines = 0
        guideBody.font = UIFont(name: "AvenirNext-Medium", size: 14) ?? .systemFont(ofSize: 14, weight: .medium)
        guideBody.textColor = UIColor.white.withAlphaComponent(0.9)
        guideBody.text =
        """
        • Tap a tile position to place a bomb. The blast clears a 3x3 area centered on that tile.
        • Clear every tile on the board to finish the stage.
        • Combo priority is: Kong (x5), Pung (x4), Run (x3), Pair (x2), then Single (x1).
        • A tile can only be used once in combo scoring.
        • Stage score bonus depends on burst efficiency:
          Use minimal bursts N: +20%
          N+3: +10%
          N+5: +5%
        • Coins are converted from final score at 100:1 (rounded down).
        • Buy stronger bombs in Bomborium to gain higher score multipliers.
        """

        view.addSubview(title)
        view.addSubview(back)
        view.addSubview(scroll)
        scroll.addSubview(stack)
        stack.addArrangedSubview(card)
        stack.addArrangedSubview(guideCard)
        card.addSubview(hLabel)
        card.addSubview(haptics)
        card.addSubview(sLabel)
        card.addSubview(sfx)
        guideCard.addSubview(guideTitle)
        guideCard.addSubview(guideBody)

        NSLayoutConstraint.activate([
            title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 14),
            title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

            back.centerYAnchor.constraint(equalTo: title.centerYAnchor),
            back.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            back.widthAnchor.constraint(equalToConstant: 94),
            back.heightAnchor.constraint(equalToConstant: 44),

            scroll.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 16),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 4),
            stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor, constant: -24),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -20),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor, constant: -48),

            hLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: 16),
            hLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: 20),
            haptics.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -16),
            haptics.centerYAnchor.constraint(equalTo: hLabel.centerYAnchor),

            sLabel.leadingAnchor.constraint(equalTo: hLabel.leadingAnchor),
            sLabel.topAnchor.constraint(equalTo: hLabel.bottomAnchor, constant: 24),
            sfx.trailingAnchor.constraint(equalTo: haptics.trailingAnchor),
            sfx.centerYAnchor.constraint(equalTo: sLabel.centerYAnchor),
            sLabel.bottomAnchor.constraint(equalTo: card.bottomAnchor, constant: -22),

            guideTitle.leadingAnchor.constraint(equalTo: guideCard.leadingAnchor, constant: 16),
            guideTitle.topAnchor.constraint(equalTo: guideCard.topAnchor, constant: 16),
            guideTitle.trailingAnchor.constraint(equalTo: guideCard.trailingAnchor, constant: -16),

            guideBody.leadingAnchor.constraint(equalTo: guideCard.leadingAnchor, constant: 16),
            guideBody.trailingAnchor.constraint(equalTo: guideCard.trailingAnchor, constant: -16),
            guideBody.topAnchor.constraint(equalTo: guideTitle.bottomAnchor, constant: 10),
            guideBody.bottomAnchor.constraint(equalTo: guideCard.bottomAnchor, constant: -16)
        ])
    }

    private func label(_ text: String) -> UILabel {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.text = text
        label.font = UIFont(name: "AvenirNext-DemiBold", size: 19) ?? .systemFont(ofSize: 19, weight: .semibold)
        label.textColor = .white
        return label
    }

    @objc private func onBack() { navigationController?.popViewController(animated: true) }
    @objc private func onHaptics(_ sender: UISwitch) { vault.isHapticsAwakened = sender.isOn }
    @objc private func onSfx(_ sender: UISwitch) { vault.isSfxAwakened = sender.isOn }
}

typealias QuartzSettingsSanctumController = SettingsViewController
