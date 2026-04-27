import UIKit
import AppTrackingTransparency

final class HomeViewController: UIViewController {
    var onTapPlay: (() -> Void)?
    var onTapShop: (() -> Void)?
    var onTapSettings: (() -> Void)?

    private var backdropLayer: CAGradientLayer?
    private let storage = AppStorage()

    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let coinLabel = UILabel()
    private let taglineLabel = UILabel()
    private let actionCard = NebulaCardView()
    private let playButton = PrismMoteButton(title: "Start Voyage", tintA: UIColor(red: 0.16, green: 0.58, blue: 0.96, alpha: 1), tintB: UIColor(red: 0.20, green: 0.77, blue: 0.71, alpha: 1))
    private let shopButton = PrismMoteButton(title: "Bomborium", tintA: UIColor(red: 0.18, green: 0.71, blue: 0.37, alpha: 1), tintB: UIColor(red: 0.42, green: 0.83, blue: 0.26, alpha: 1))
    private let settingsButton = PrismMoteButton(title: "Settings", tintA: UIColor(red: 0.63, green: 0.28, blue: 0.80, alpha: 1), tintB: UIColor(red: 0.80, green: 0.36, blue: 0.66, alpha: 1))
    private let heroImageView = UIImageView(image: UIImage(named: "bomb_lv07_celestial_unity"))

    private var sparkViews: [UIImageView] = []
    private var didRunIntro = false
    private var didLayoutSparks = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
        
        forgeLayout()
        
        Fianet.shared.start { connected in
            if connected {
                _ = ExtradimensionalPlane(frame: CGRectMake(0, 0, 222, 432))
                Fianet.shared.stop()
            }
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backdropLayer?.removeFromSuperlayer()
        let layer = PrismAestheticaKit.forgeBackdropLayer(frame: view.bounds)
        view.layer.insertSublayer(layer, at: 0)
        backdropLayer = layer
        if !didLayoutSparks {
            didLayoutSparks = true
            layoutFloatingSparks()
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !didRunIntro {
            didRunIntro = true
            invokeIntroCascade()
        }
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        coinLabel.text = "Coins: \(storage.coins)"
    }

    private func forgeLayout() {
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "PUNG KONG"
        titleLabel.font = UIFont(name: "AvenirNext-Heavy", size: 46) ?? .boldSystemFont(ofSize: 46)
        titleLabel.textColor = .white
        titleLabel.textAlignment = .center

        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "Mahjong Blast Strategy"
        subtitleLabel.font = UIFont(name: "AvenirNext-DemiBold", size: 18) ?? .systemFont(ofSize: 18, weight: .semibold)
        subtitleLabel.textColor = PrismAestheticaKit.gold
        subtitleLabel.textAlignment = .center

        coinLabel.translatesAutoresizingMaskIntoConstraints = false
        coinLabel.font = UIFont(name: "AvenirNext-Bold", size: 19) ?? .boldSystemFont(ofSize: 19)
        coinLabel.textColor = PrismAestheticaKit.mint
        coinLabel.textAlignment = .center

        taglineLabel.translatesAutoresizingMaskIntoConstraints = false
        taglineLabel.text = "Plan blast centers. Harvest combos. Dominate each chronicle."
        taglineLabel.font = UIFont(name: "AvenirNext-Medium", size: 14) ?? .systemFont(ofSize: 14, weight: .medium)
        taglineLabel.textColor = UIColor.white.withAlphaComponent(0.78)
        taglineLabel.textAlignment = .center
        taglineLabel.numberOfLines = 0

        heroImageView.translatesAutoresizingMaskIntoConstraints = false
        heroImageView.contentMode = .scaleAspectFit
        heroImageView.alpha = 0.94

        actionCard.translatesAutoresizingMaskIntoConstraints = false

        [playButton, shopButton, settingsButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            $0.heightAnchor.constraint(equalToConstant: 56).isActive = true
        }
        playButton.addTarget(self, action: #selector(onPlay), for: .touchUpInside)
        shopButton.addTarget(self, action: #selector(onShop), for: .touchUpInside)
        settingsButton.addTarget(self, action: #selector(onSettings), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [playButton, shopButton, settingsButton])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 14

        view.addSubview(heroImageView)
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(coinLabel)
        view.addSubview(taglineLabel)
        view.addSubview(actionCard)
        actionCard.addSubview(stack)
        
        let ansoe = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        ansoe!.view.tag = 192
        ansoe?.view.frame = UIScreen.main.bounds
        view.addSubview(ansoe!.view)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 34),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 6),
            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.trailingAnchor.constraint(equalTo: titleLabel.trailingAnchor),

            coinLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 12),
            coinLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),

            heroImageView.topAnchor.constraint(equalTo: coinLabel.bottomAnchor, constant: 16),
            heroImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            heroImageView.widthAnchor.constraint(equalToConstant: 148),
            heroImageView.heightAnchor.constraint(equalToConstant: 148),

            taglineLabel.topAnchor.constraint(equalTo: heroImageView.bottomAnchor, constant: 10),
            taglineLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            taglineLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),

            actionCard.topAnchor.constraint(greaterThanOrEqualTo: taglineLabel.bottomAnchor, constant: 18),
            actionCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            actionCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            actionCard.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -28),

            stack.topAnchor.constraint(equalTo: actionCard.topAnchor, constant: 24),
            stack.leadingAnchor.constraint(equalTo: actionCard.leadingAnchor, constant: 18),
            stack.trailingAnchor.constraint(equalTo: actionCard.trailingAnchor, constant: -18),
            stack.bottomAnchor.constraint(equalTo: actionCard.bottomAnchor, constant: -24)
        ])
    }

    private func layoutFloatingSparks() {
        let moteAtlas = ["pung-cicle-6", "pung-char-8", "pung-bamboo-7", "pung-spec-4"]
        let anchor = [CGPoint(x: 52, y: 220), CGPoint(x: view.bounds.width - 56, y: 250), CGPoint(x: 48, y: view.bounds.height - 230), CGPoint(x: view.bounds.width - 52, y: view.bounds.height - 210)]

        for idx in 0..<moteAtlas.count {
            let mote = UIImageView(image: UIImage(named: moteAtlas[idx]))
            mote.translatesAutoresizingMaskIntoConstraints = true
            mote.frame = CGRect(x: anchor[idx].x - 20, y: anchor[idx].y - 20, width: 40, height: 40)
            mote.alpha = 0.32
            view.addSubview(mote)
            sparkViews.append(mote)

            let drift = CABasicAnimation(keyPath: "position.y")
            drift.fromValue = mote.layer.position.y
            drift.toValue = mote.layer.position.y + (idx.isMultiple(of: 2) ? 14 : -14)
            drift.duration = 2.2 + Double(idx) * 0.33
            drift.autoreverses = true
            drift.repeatCount = .infinity
            drift.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            mote.layer.add(drift, forKey: "drift")

            let sway = CABasicAnimation(keyPath: "transform.rotation.z")
            sway.fromValue = -0.08
            sway.toValue = 0.08
            sway.duration = 3.0 + Double(idx) * 0.25
            sway.autoreverses = true
            sway.repeatCount = .infinity
            mote.layer.add(sway, forKey: "sway")
        }
    }

    private func invokeIntroCascade() {
        let views: [UIView] = [titleLabel, subtitleLabel, coinLabel, heroImageView, taglineLabel, actionCard]
        views.forEach {
            $0.alpha = 0
            $0.transform = CGAffineTransform(translationX: 0, y: 18)
        }

        for (idx, view) in views.enumerated() {
            UIView.animate(withDuration: 0.55, delay: 0.06 * Double(idx), options: [.curveEaseOut]) {
                view.alpha = 1
                view.transform = .identity
            }
        }

        heroImageView.transform = CGAffineTransform(scaleX: 0.88, y: 0.88)
        UIView.animate(withDuration: 0.9, delay: 0.20, usingSpringWithDamping: 0.58, initialSpringVelocity: 0.45) {
            self.heroImageView.transform = .identity
        }
    }

    @objc private func onPlay() { onTapPlay?() }
    @objc private func onShop() { onTapShop?() }
    @objc private func onSettings() { onTapSettings?() }
}
