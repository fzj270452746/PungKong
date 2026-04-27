import UIKit

final class LevelSelectViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    var onPickLevel: ((Int) -> Void)?

    private var backdropLayer: CAGradientLayer?
    private let vault = ParallaxVault()
    private let levels = Array(1...NebulaCampaignAtlas.allCodices.count)
    private let hintGlyph = UILabel()

    private lazy var grid: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 12
        layout.minimumLineSpacing = 12
        let view = UICollectionView(frame: .zero, collectionViewLayout: layout)
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .clear
        view.register(HelixLevelCell.self, forCellWithReuseIdentifier: "helix")
        view.dataSource = self
        view.delegate = self
        return view
    }()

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

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard let cells = grid.visibleCells as? [HelixLevelCell] else { return }
        for (idx, cell) in cells.enumerated() {
            cell.alpha = 0
            cell.transform = CGAffineTransform(scaleX: 0.92, y: 0.92)
            UIView.animate(withDuration: 0.32, delay: 0.015 * Double(idx), options: [.curveEaseOut]) {
                cell.alpha = 1
                cell.transform = .identity
            }
        }
    }

    private func forgeLayout() {
        let back = PrismMoteButton(title: "Back", tintA: UIColor(red: 0.56, green: 0.26, blue: 0.80, alpha: 1), tintB: UIColor(red: 0.72, green: 0.32, blue: 0.68, alpha: 1))
        back.translatesAutoresizingMaskIntoConstraints = false
        back.addTarget(self, action: #selector(onBack), for: .touchUpInside)

        let title = UILabel()
        title.translatesAutoresizingMaskIntoConstraints = false
        title.text = "Select Chronicle"
        title.font = UIFont(name: "AvenirNext-Heavy", size: 26) ?? .boldSystemFont(ofSize: 26)
        title.textColor = .white

        hintGlyph.translatesAutoresizingMaskIntoConstraints = false
        hintGlyph.text = "Each card shows difficulty, target bursts and your best score."
        hintGlyph.font = UIFont(name: "AvenirNext-Medium", size: 14) ?? .systemFont(ofSize: 14, weight: .medium)
        hintGlyph.textColor = UIColor.white.withAlphaComponent(0.78)
        hintGlyph.numberOfLines = 0

        view.addSubview(title)
        view.addSubview(back)
        view.addSubview(hintGlyph)
        view.addSubview(grid)

        NSLayoutConstraint.activate([
            title.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 14),
            title.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),

            back.centerYAnchor.constraint(equalTo: title.centerYAnchor),
            back.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            back.widthAnchor.constraint(equalToConstant: 94),
            back.heightAnchor.constraint(equalToConstant: 44),

            hintGlyph.topAnchor.constraint(equalTo: title.bottomAnchor, constant: 8),
            hintGlyph.leadingAnchor.constraint(equalTo: title.leadingAnchor),
            hintGlyph.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            grid.topAnchor.constraint(equalTo: hintGlyph.bottomAnchor, constant: 14),
            grid.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            grid.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            grid.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12)
        ])
    }

    @objc private func onBack() { navigationController?.popViewController(animated: true) }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { levels.count }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "helix", for: indexPath) as? HelixLevelCell else {
            return UICollectionViewCell()
        }

        let level = levels[indexPath.item]
        let codex = NebulaCampaignAtlas.allCodices[level - 1]
        let minimal = TessellaBlastOracle.calcMinimalBursts(for: codex)
        let difficulty = riddleDifficulty(codex: codex, minimalBursts: minimal)
        let best = vault.ladderScores(level: level).first

        cell.rebind(level: level, minimalBursts: minimal, difficulty: difficulty, bestScore: best)
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        onPickLevel?(indexPath.item)
    }

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let columns: CGFloat = traitCollection.horizontalSizeClass == .regular ? 3 : 2
        let totalGap = (columns - 1) * 12
        let width = floor((collectionView.bounds.width - totalGap) / columns)
        return CGSize(width: width, height: width * 0.76)
    }

    private func riddleDifficulty(codex: LatticeCodex, minimalBursts: Int) -> String {
        let weight = codex.awakenCount + minimalBursts * 4
        switch weight {
        case ..<55: return "Easy"
        case 55..<72: return "Normal"
        case 72..<90: return "Hard"
        default: return "Expert"
        }
    }
}

typealias HelixLevelVaultController = LevelSelectViewController

final class HelixLevelCell: UICollectionViewCell {
    private let levelGlyph = UILabel()
    private let difficultyGlyph = UILabel()
    private let objectiveGlyph = UILabel()
    private let bestGlyph = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        contentView.backgroundColor = UIColor(red: 0.17, green: 0.23, blue: 0.40, alpha: 0.92)
        contentView.layer.cornerRadius = 14
        contentView.layer.borderColor = UIColor.white.withAlphaComponent(0.17).cgColor
        contentView.layer.borderWidth = 1

        levelGlyph.translatesAutoresizingMaskIntoConstraints = false
        levelGlyph.font = UIFont(name: "AvenirNext-Bold", size: 24) ?? .boldSystemFont(ofSize: 24)
        levelGlyph.textColor = .white

        difficultyGlyph.translatesAutoresizingMaskIntoConstraints = false
        difficultyGlyph.font = UIFont(name: "AvenirNext-DemiBold", size: 13) ?? .systemFont(ofSize: 13, weight: .semibold)
        difficultyGlyph.textColor = UIColor(red: 1.0, green: 0.87, blue: 0.44, alpha: 1)

        objectiveGlyph.translatesAutoresizingMaskIntoConstraints = false
        objectiveGlyph.font = UIFont(name: "AvenirNext-Medium", size: 12) ?? .systemFont(ofSize: 12, weight: .medium)
        objectiveGlyph.textColor = UIColor.white.withAlphaComponent(0.82)

        bestGlyph.translatesAutoresizingMaskIntoConstraints = false
        bestGlyph.font = UIFont(name: "AvenirNext-Bold", size: 12) ?? .boldSystemFont(ofSize: 12)
        bestGlyph.textColor = UIColor(red: 0.62, green: 0.95, blue: 0.66, alpha: 1)

        [levelGlyph, difficultyGlyph, objectiveGlyph, bestGlyph].forEach(contentView.addSubview)

        NSLayoutConstraint.activate([
            levelGlyph.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            levelGlyph.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 12),

            difficultyGlyph.topAnchor.constraint(equalTo: levelGlyph.bottomAnchor, constant: 10),
            difficultyGlyph.leadingAnchor.constraint(equalTo: levelGlyph.leadingAnchor),

            objectiveGlyph.topAnchor.constraint(equalTo: difficultyGlyph.bottomAnchor, constant: 8),
            objectiveGlyph.leadingAnchor.constraint(equalTo: levelGlyph.leadingAnchor),

            bestGlyph.topAnchor.constraint(equalTo: objectiveGlyph.bottomAnchor, constant: 8),
            bestGlyph.leadingAnchor.constraint(equalTo: levelGlyph.leadingAnchor)
        ])
    }

    required init?(coder: NSCoder) { nil }

    func rebind(level: Int, minimalBursts: Int, difficulty: String, bestScore: Int?) {
        levelGlyph.text = "Chronicle \(level)"
        difficultyGlyph.text = "Difficulty: \(difficulty)"
        objectiveGlyph.text = "Target bursts: \(minimalBursts)"

        if let bestScore {
            bestGlyph.text = "Best: \(bestScore)"
        } else {
            bestGlyph.text = "Best: --"
        }
    }
}
