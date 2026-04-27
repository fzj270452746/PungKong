import UIKit
import SpriteKit

final class EchelonPortalController: UIViewController {
    private var prismView: SKView {
        guard let view = view as? SKView else {
            let fallback = SKView(frame: .zero)
            return fallback
        }
        return view
    }

    override func loadView() {
        view = SKView(frame: UIScreen.main.bounds)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        chromaBootstrap()
    }

    override var prefersStatusBarHidden: Bool { true }

    override var preferredScreenEdgesDeferringSystemGestures: UIRectEdge { [.bottom] }

    private func chromaBootstrap() {
        let nexus = GameScene(size: view.bounds.size, level: 0)
        prismView.ignoresSiblingOrder = true
        prismView.presentScene(nexus)
    }
}
