//
//  WelcomeViewController.swift
//  CHRGUP
//
//  Created by Jithin Kamatham on 27/02/25.
//

import UIKit
import Lottie

class WelcomeViewController: UIViewController {
    @IBOutlet weak var overlayView: UIView!
    @IBOutlet weak var welcomeLabel: UILabel!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var vStackView: UIStackView!
    @IBOutlet weak var backgroundImageView: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        overlayView.translatesAutoresizingMaskIntoConstraints = false
        configureUi()
        UserDefaultManager.shared.setOnboardingCompleted(true)
        UserDefaultManager.shared.resetFavouriteLocations()
        
    }
    override func viewWillAppear(_ animated: Bool) {
        navigationController?.navigationBar.tintColor = .clear
    }

    @IBAction func ContinueButtonPressed(_ sender: Any) {
        navigateToSignIn(with: .SignIn)
    }
    func configureUi() {
        overlayView.layer.cornerRadius = 20
        overlayView.backgroundColor = ColorManager.backgroundColor.withAlphaComponent(0.8)
        UIView.animate(withDuration: 0.5) {
            self.overlayView.center.y -= self.overlayView.frame.height
        }
        
        continueButton.layer.cornerRadius = 20
        continueButton.translatesAutoresizingMaskIntoConstraints = false
        continueButton.heightAnchor.constraint(equalToConstant: 50).isActive = true
        continueButton.backgroundColor = ColorManager.buttonTintColor
        continueButton.setTitle(AppStrings.Welcome.continueButtonTitle, for: .normal)
        continueButton.setTitleColor(ColorManager.backgroundColor, for: .normal)
        continueButton.titleLabel?.font = FontManager.bold(size: 18)
        
        continueButton.imageView?.tintColor = ColorManager.backgroundColor
        
        welcomeLabel.text = AppStrings.Welcome.welcomeTitle
        welcomeLabel.textColor = ColorManager.textColor
        welcomeLabel.font = FontManager.bold(size: 32)

        navigationItem.backButtonTitle = ""

    }
    @objc func SignUplabelTapped() {
        navigateToSignIn(with: .SignUp)
    }
    
    func navigateToSignIn(with : AuthMode){
        navigationController?.navigationBar.tintColor = ColorManager.buttonTintColor
        let loginVc = MobileNumberViewController()
        loginVc.viewModel = LoginViewModel(networkManager: NetworkManager.shared)
        navigationController?.navigationBar.isHidden = false
        navigationController?.pushViewController(loginVc, animated: true)
        
    }
}
