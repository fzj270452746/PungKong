import UIKit

final class AppRouter {
    let navigationController: UINavigationController

    init() {
        let home = HomeViewController()
        navigationController = UINavigationController(rootViewController: home)
        navigationController.setNavigationBarHidden(true, animated: false)

        home.onTapPlay = { [weak self] in self?.showLevelSelect() }
        home.onTapShop = { [weak self] in self?.showShop() }
        home.onTapSettings = { [weak self] in self?.showSettings() }
    }

    func showLevelSelect() {
        let viewController = LevelSelectViewController()
        viewController.onPickLevel = { [weak self] level in self?.showGame(level: level) }
        navigationController.pushViewController(viewController, animated: true)
    }

    func showGame(level: Int) {
        let viewController = GameViewController(level: level)
        viewController.onTapQuit = { [weak self] in self?.navigationController.popToRootViewController(animated: true) }
        viewController.onTapShop = { [weak self] in self?.showShop() }
        navigationController.pushViewController(viewController, animated: true)
    }

    func showShop() {
        let viewController = ShopViewController()
        navigationController.pushViewController(viewController, animated: true)
    }

    func showSettings() {
        let viewController = SettingsViewController()
        navigationController.pushViewController(viewController, animated: true)
    }
}
