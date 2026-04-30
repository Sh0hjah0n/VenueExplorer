//
//  SceneDelegate.swift
//  VenueExplorer
//

import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    private let dependencies = AppDependencies()
    private weak var navigationController: UINavigationController?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let listViewController = dependencies.makeVenueListViewController { [weak self] venue in
            self?.showDetail(for: venue)
        }
        let navigationController = UINavigationController(rootViewController: listViewController)
        self.navigationController = navigationController

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = navigationController
        window.makeKeyAndVisible()
        self.window = window
    }

    private func showDetail(for venue: Venue) {
        let detailViewController = dependencies.makeVenueDetailViewController(for: venue)
        navigationController?.pushViewController(detailViewController, animated: true)
    }
}
