import UIKit
import SpriteKit

final class GameViewController: UIViewController, GameSceneBridge {
    var onTapQuit: (() -> Void)?
    var onTapShop: (() -> Void)?

    private let level: Int

    init(level: Int) {
        self.level = level
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) { nil }

    override func loadView() {
        view = SKView(frame: UIScreen.main.bounds)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        let skView = view as? SKView
        let scene = GameScene(size: view.bounds.size, level: level)
        scene.bridge = self
        skView?.ignoresSiblingOrder = true
        skView?.presentScene(scene)
    }

    override var prefersStatusBarHidden: Bool { false }

    func gameSceneDidRequestQuit() {
        onTapQuit?()
    }

    func gameSceneDidRequestShop() {
        onTapShop?()
    }
}
