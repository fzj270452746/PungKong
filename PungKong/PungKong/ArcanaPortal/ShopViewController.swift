import UIKit

final class ShopViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private var backdropLayer: CAGradientLayer?
    private let vault = ParallaxVault()
    private let table = UITableView(frame: .zero, style: .plain)
    private let coinGlyph = UILabel()
    private let tipShell = UIView()
    private let tipGlyph = UILabel()
    private var tipHideTask: DispatchWorkItem?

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

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        coinGlyph.text = "Coins: \(vault.auricCoins)"
        table.reloadData()
    }

    private func forgeLayout() {
        let back = PrismMoteButton(title: "Back", tintA: UIColor(red: 0.56, green: 0.26, blue: 0.80, alpha: 1), tintB: UIColor(red: 0.72, green: 0.32, blue: 0.68, alpha: 1))
        back.translatesAutoresizingMaskIntoConstraints = false
        back.addTarget(self, action: #selector(onBack), for: .touchUpInside)

        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        title.text = "Bomborium"
        title.font = UIFont(name: "AvenirNext-Heavy", size: 33) ?? .boldSystemFont(ofSize: 33)
        title.textColor = .white

        coinGlyph.translatesAutoresizingMaskIntoConstraints = false
        coinGlyph.font = UIFont(name: "AvenirNext-Bold", size: 18) ?? .boldSystemFont(ofSize: 18)
        coinGlyph.textColor = PrismAestheticaKit.mint

        table.translatesAutoresizingMaskIntoConstraints = false
        table.backgroundColor = .clear
        table.separatorStyle = .none
        table.register(BorealBombRow.self, forCellReuseIdentifier: "bomb-row")
        table.dataSource = self
        table.delegate = self

        view.addSubview(title)
        view.addSubview(back)
        view.addSubview(coinGlyph)
        view.addSubview(table)
        view.addSubview(tipShell)

        tipShell.translatesAutoresizingMaskIntoConstraints = false
        tipShell.backgroundColor = UIColor(red: 0.10, green: 0.14, blue: 0.25, alpha: 0.96)
        tipShell.layer.cornerRadius = 12
        tipShell.layer.borderWidth = 1
        tipShell.layer.borderColor = UIColor.white.withAlphaComponent(0.18).cgColor
        tipShell.alpha = 0
        tipShell.isUserInteractionEnabled = false

        tipGlyph.translatesAutoresizingMaskIntoConstraints = false
        tipGlyph.font = UIFont(name: "AvenirNext-DemiBold", size: 14) ?? .systemFont(ofSize: 14, weight: .semibold)
        tipGlyph.textColor = UIColor.white
        tipGlyph.numberOfLines = 2
        tipGlyph.textAlignment = .center
        tipShell.addSubview(tipGlyph)

        NSLayoutConstraint.activate([
            title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 14),
            title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

            back.centerYAnchor.constraint(equalTo: title.centerYAnchor),
            back.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            back.widthAnchor.constraint(equalToConstant: 94),
            back.heightAnchor.constraint(equalToConstant: 44),

            coinGlyph.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 8),
            coinGlyph.leadingAnchor.constraint(equalTo: title.leadingAnchor),

            table.topAnchor.constraint(equalTo: coinGlyph.bottomAnchor, constant: 12),
            table.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            table.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            table.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8),

            tipShell.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            tipShell.topAnchor.constraint(equalTo: coinGlyph.bottomAnchor, constant: 6),
            tipShell.widthAnchor.constraint(lessThanOrEqualTo: view.widthAnchor, multiplier: 0.85),

            tipGlyph.topAnchor.constraint(equalTo: tipShell.topAnchor, constant: 10),
            tipGlyph.bottomAnchor.constraint(equalTo: tipShell.bottomAnchor, constant: -10),
            tipGlyph.leadingAnchor.constraint(equalTo: tipShell.leadingAnchor, constant: 14),
            tipGlyph.trailingAnchor.constraint(equalTo: tipShell.trailingAnchor, constant: -14)
        ])
    }

    @objc private func onBack() { navigationController?.popViewController(animated: true) }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        NebulaCampaignAtlas.allBombTiers.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat { 88 }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "bomb-row", for: indexPath) as? BorealBombRow else {
            return UITableViewCell()
        }

        let tier = NebulaCampaignAtlas.allBombTiers[indexPath.row]
        let unlocked = vault.unlockedBombAegis
        let selected = vault.selectedBombAegis

        let state: BorealBombRow.State
        if tier.id <= unlocked {
            state = tier.id == selected ? .equipped : .equipable
        } else if tier.id == unlocked + 1 {
            state = .purchasable
        } else {
            state = .locked
        }

        cell.rebind(tier: tier, state: state)
        cell.onTap = { [weak self] in
            guard let self else { return }
            switch state {
            case .equipped:
                self.showTip("Already equipped.")
                return
            case .equipable:
                self.vault.selectedBombAegis = tier.id
                self.showTip("\(tier.epithet) equipped.")
            case .purchasable:
                guard self.vault.auricCoins >= tier.tariffCoins else {
                    self.showTip("Not enough coins. Need \(tier.tariffCoins) coins.")
                    return
                }
                self.vault.auricCoins -= tier.tariffCoins
                self.vault.unlockedBombAegis = tier.id
                self.vault.selectedBombAegis = tier.id
                self.showTip("Unlocked \(tier.epithet)!")
            case .locked:
                self.showTip("Unlock previous bomb tier first.")
                return
            }
            self.coinGlyph.text = "Coins: \(self.vault.auricCoins)"
            self.table.reloadData()
        }
        return cell
    }

    private func showTip(_ text: String) {
        tipHideTask?.cancel()
        tipGlyph.text = text

        UIView.animate(withDuration: 0.18) {
            self.tipShell.alpha = 1
        }

        let task = DispatchWorkItem { [weak self] in
            UIView.animate(withDuration: 0.22) {
                self?.tipShell.alpha = 0
            }
        }
        tipHideTask = task
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.4, execute: task)
    }
}

typealias BorealBombBazaarController = ShopViewController

final class BorealBombRow: UITableViewCell {
    enum State { case equipped, equipable, purchasable, locked }
    var onTap: (() -> Void)?

    private let icon = UIImageView()
    private let title = UILabel()
    private let subtitle = UILabel()
    private let action = UIButton(type: .system)
    private let shell = NebulaCardView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none

        shell.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(shell)

        icon.translatesAutoresizingMaskIntoConstraints = false
        icon.contentMode = .scaleAspectFit

        title.translatesAutoresizingMaskIntoConstraints = false
        title.font = UIFont(name: "AvenirNext-Bold", size: 16) ?? .boldSystemFont(ofSize: 16)
        title.textColor = .white

        subtitle.translatesAutoresizingMaskIntoConstraints = false
        subtitle.font = UIFont(name: "AvenirNext-DemiBold", size: 14) ?? .systemFont(ofSize: 14, weight: .semibold)
        subtitle.textColor = PrismAestheticaKit.gold

        action.translatesAutoresizingMaskIntoConstraints = false
        action.layer.cornerRadius = 10
        action.layer.masksToBounds = true
        action.titleLabel?.font = UIFont(name: "AvenirNext-Bold", size: 14) ?? .boldSystemFont(ofSize: 14)
        action.setTitleColor(.white, for: .normal)
        action.addTarget(self, action: #selector(onAction), for: .touchUpInside)

        shell.addSubview(icon)
        shell.addSubview(title)
        shell.addSubview(subtitle)
        shell.addSubview(action)

        NSLayoutConstraint.activate([
            shell.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4),
            shell.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4),
            shell.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 4),
            shell.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),

            icon.leadingAnchor.constraint(equalTo: shell.leadingAnchor, constant: 12),
            icon.centerYAnchor.constraint(equalTo: shell.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 50),
            icon.heightAnchor.constraint(equalToConstant: 50),

            title.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 10),
            title.topAnchor.constraint(equalTo: shell.topAnchor, constant: 16),

            subtitle.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            subtitle.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 4),

            action.trailingAnchor.constraint(equalTo: shell.trailingAnchor, constant: -12),
            action.centerYAnchor.constraint(equalTo: shell.centerYAnchor),
            action.widthAnchor.constraint(equalToConstant: 94),
            action.heightAnchor.constraint(equalToConstant: 38)
        ])
    }

    required init?(coder: NSCoder) { nil }

    func rebind(tier: EtherBombTier, state: State) {
        icon.image = UIImage(named: tier.atlasKey)
        title.text = tier.epithet
        subtitle.text = tier.tariffCoins == 0 ? "Default   +0%" : "\(tier.tariffCoins) coins   +\(Int(tier.auricSurge * 100))%"

        switch state {
        case .equipped:
            action.backgroundColor = UIColor(red: 0.18, green: 0.72, blue: 0.45, alpha: 1)
            action.setTitle("EQUIPPED", for: .normal)
        case .equipable:
            action.backgroundColor = UIColor(red: 0.17, green: 0.48, blue: 0.91, alpha: 1)
            action.setTitle("EQUIP", for: .normal)
        case .purchasable:
            action.backgroundColor = UIColor(red: 0.86, green: 0.46, blue: 0.20, alpha: 1)
            action.setTitle("BUY", for: .normal)
        case .locked:
            action.backgroundColor = UIColor(white: 0.42, alpha: 1)
            action.setTitle("LOCKED", for: .normal)
        }
    }

    @objc private func onAction() { onTap?() }
}
