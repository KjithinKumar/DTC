//
//  MobileNumberViewController.swift
//  CHRGUP
//
//  Created by Jithin Kamatham on 28/02/25.
//

import UIKit

enum AuthMode {
    case SignIn
    case SignUp
}

class MobileNumberViewController: UIViewController {
    
    @IBOutlet weak var passwordLabel: UILabel!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var welcomeLabel: UILabel!
    @IBOutlet weak var welcomeSubtitleLabel: UILabel!
    @IBOutlet weak var mobileNumberLabel: UILabel!
    @IBOutlet weak var mobileNumberTextField: UITextField!
    @IBOutlet weak var signInButton: UIButton!
    @IBOutlet weak var checkButton: UIButton!
    @IBOutlet weak var termsLabel: UILabel!
    @IBOutlet weak var TermsStackView: UIStackView!
    
    var authMode: AuthMode = .SignIn
    private var isChecked : Bool = false
    private var isValidMobileNumber: Bool = false
    private var isSendingOtp : Bool = false
    var viewModel : LoginViewModelInterface?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        configureAuth()
        configureUi()
        configureNavBar()
        observeKeyboardNotifications()
        mobileNumberTextField.becomeFirstResponder()
    }
    deinit {
        removeKeyboardNotifications()
    }
    
    override func viewWillDisappear (_ animated: Bool) {
        view.endEditing(true)
        enableButtonAndRemoveIndicator(signInButton)
        isSendingOtp = false
        signInButton.setTitleColor(ColorManager.buttonTextColor, for: .normal)
    }
    
    func configureAuth() {
        welcomeLabel.text = AppStrings.Auth.welcomBackTitle
        welcomeSubtitleLabel.text = AppStrings.Auth.welcomeSubtitle
        signInButton.setTitle(AppStrings.Auth.signInButtonTitle, for: .normal)
        signInButton.titleLabel?.font = FontManager.bold(size: 17)
        signInButton.setTitleColor(ColorManager.backgroundColor, for: .normal)
        
    }
    func configureUi(){
        view.backgroundColor = ColorManager.secondaryBackgroundColor
        
        welcomeLabel.font = FontManager.bold()
        welcomeLabel.textColor = ColorManager.textColor
        
        welcomeSubtitleLabel.textColor = ColorManager.subtitleTextColor
        welcomeSubtitleLabel.font = FontManager.regular()
        
        mobileNumberTextField.translatesAutoresizingMaskIntoConstraints = false
        mobileNumberTextField.delegate = self
        mobileNumberTextField.backgroundColor = ColorManager.backgroundColor
        mobileNumberTextField.layer.cornerRadius = 8
        mobileNumberTextField.layer.masksToBounds = true
        mobileNumberTextField.textColor = ColorManager.primaryTextColor
        mobileNumberTextField.tintColor = ColorManager.primaryColor
        mobileNumberTextField.font = FontManager.bold(size: 18)
        mobileNumberTextField.tag = 0
        mobileNumberTextField.layer.borderWidth = 1
        mobileNumberTextField.layer.borderColor = ColorManager.thirdBackgroundColor.cgColor
        mobileNumberTextField.textContentType = .username
        mobileNumberTextField.autocapitalizationType = .none
        mobileNumberTextField.autocorrectionType = .no
        
        passwordTextField.delegate = self
        passwordTextField.backgroundColor = ColorManager.backgroundColor
        passwordTextField.layer.cornerRadius = 8
        passwordTextField.layer.masksToBounds = true
        passwordTextField.textColor = ColorManager.primaryTextColor
        passwordTextField.tintColor = ColorManager.primaryColor
        passwordTextField.font = FontManager.bold(size: 18)
        passwordTextField.tag = 1
        passwordTextField.layer.borderWidth = 1
        passwordTextField.layer.borderColor = ColorManager.thirdBackgroundColor.cgColor
        passwordTextField.textContentType = .password
        passwordTextField.isSecureTextEntry = true
        

        mobileNumberLabel.textColor = ColorManager.textColor
        mobileNumberLabel.font = FontManager.regular()
        
        signInButton.translatesAutoresizingMaskIntoConstraints = false
        signInButton.backgroundColor = ColorManager.thirdBackgroundColor
        signInButton.layer.cornerRadius = 20
        signInButton.isEnabled = false
        
        termsLabel.isUserInteractionEnabled = true
        termsLabel.textColor = ColorManager.textColor
        termsLabel.font = FontManager.light()
        let text = AppStrings.Auth.terms
        let termsRange = (text as NSString).range(of: "Terms & Conditions")
        let privacyRange = (text as NSString).range(of: "Privacy\nPolicy")
        let cancelationRange = (text as NSString).range(of: "Cancelation & Refund Policy")
        let AttributedString = NSMutableAttributedString(string: AppStrings.Auth.terms)
        AttributedString.addAttribute(.foregroundColor, value: ColorManager.primaryTextColor, range: termsRange)
        AttributedString.addAttribute(.foregroundColor, value: ColorManager.primaryTextColor, range: privacyRange)
        AttributedString.addAttribute(.foregroundColor, value: ColorManager.primaryTextColor, range: cancelationRange)
        termsLabel.attributedText = AttributedString
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTermsTap))
        termsLabel.addGestureRecognizer(tapGesture)
        
        checkButton.backgroundColor = ColorManager.backgroundColor
        checkButton.setImage(nil, for: .normal)
        checkButton.tintColor = ColorManager.backgroundColor
        checkButton.layer.cornerRadius = 10
        
        let gesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(gesture)
        
        mobileNumberTextField.addTarget(self, action: #selector(textFieldsDidChange), for: .editingChanged)
        passwordTextField.addTarget(self, action: #selector(textFieldsDidChange), for: .editingChanged)

    }
    func configureNavBar() {
        
    }
    func openURL(_ urlString: String) {
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
    @IBAction func checkButtonPressed(_ sender: Any) {
        isChecked.toggle()
        if isChecked {
            checkButton.tintColor = ColorManager.primaryColor
            signInButton.isEnabled = true
        }else{
            checkButton.tintColor = ColorManager.backgroundColor
            signInButton.isEnabled = false
        }
        updateSignInButtonState()
    }
    func updateSignInButtonState(){
        if isChecked && isValidMobileNumber{
            signInButton.isEnabled = true
            signInButton.backgroundColor = ColorManager.primaryColor
            signInButton.setTitleColor(ColorManager.buttonTextColor, for: .normal)
        }else{
            signInButton.isEnabled = false
            signInButton.backgroundColor = ColorManager.thirdBackgroundColor
            signInButton.setTitleColor(ColorManager.backgroundColor, for: .normal)

        }
    }
    @IBAction func signInButtonTapped(_ sender: Any) {
        isSendingOtp = true
        if isSendingOtp {
            disableButtonWithActivityIndicator(signInButton)
        }
        let signinDetails = SignInModel(driverId: mobileNumberTextField.text ?? "", password: passwordTextField.text ?? "")
        viewModel?.loginWith(details: signinDetails) { [weak self] result in
            guard let self = self else {return}
            switch result{
            case .success(let response):
                if response.success{
                    if let userProfile = response.data, let token = response.token{
                        UserDefaultManager.shared.saveUserProfile(userProfile)
                        UserDefaultManager.shared.saveSelectedVehicle(userProfile.userVehicle[0])
                        UserDefaultManager.shared.setJWTToken(token)
                        if let favouriteLocations = userProfile.userFavouriteChargerLocations{
                            favouriteLocations.forEach { id in
                                UserDefaultManager.shared.saveFavouriteLocation(id)
                            }
                        }
                        if let sessionId = response.sessionId, let status = response.status,let startTime = response.startTime, let locationId = response.locationId, let chargerId = response.chargerId{
                            UserDefaultManager.shared.saveSessionId(sessionId)
                            if status == "Started"{
                                UserDefaultManager.shared.saveChargerId(chargerId)
                                UserDefaultManager.shared.saveSessionStatus(status)
                                UserDefaultManager.shared.saveSessionStartTime(startTime)
                                UserDefaultManager.shared.saveScannedLocation(locationId)
                                
                            }
                        }
                       navigateToMaps()
                    }
                
                }else {
                    self.showAlert(title: "Error", message: response.message ?? "")
                }
            case .failure(let error):
                AppErrorHandler.handle(error, in: self)
            }
            DispatchQueue.main.async {
                self.enableButtonAndRemoveIndicator(self.signInButton)
            }
        }
        
    }
}

extension MobileNumberViewController : UITextFieldDelegate {
    @objc private func textFieldsDidChange() {
        let isMobileNotEmpty = !(mobileNumberTextField.text ?? "").isEmpty
        let isPasswordNotEmpty = !(passwordTextField.text ?? "").isEmpty
        
        isValidMobileNumber = isMobileNotEmpty && isPasswordNotEmpty
        updateSignInButtonState()
    }
    func navigateToMaps(){
        DispatchQueue.main.async{ [weak self] in
            guard let self = self else { return }
            let MapVc = MapScreenViewController()
            iOSWatchSessionManger.shared.sendStatusToWatch()
            MapVc.viewModel = MapScreenViewModel(networkManager: NetworkManager.shared)
            self.navigationController?.navigationBar.isHidden = false
            self.navigationController?.navigationBar.isTranslucent = false
            let appearance = UINavigationBarAppearance()
            appearance.configureWithTransparentBackground()
            appearance.backgroundColor = ColorManager.secondaryBackgroundColor
            appearance.titleTextAttributes = [.foregroundColor: ColorManager.textColor]
            self.navigationController?.navigationBar.standardAppearance = appearance
            self.navigationController?.navigationBar.scrollEdgeAppearance = appearance
            self.navigationController?.navigationBar.compactAppearance = appearance
            self.navigationController?.setViewControllers([MapVc], animated: true)
        }
    }
}

extension MobileNumberViewController{
    @objc func handleTermsTap(_ gesture : UITapGestureRecognizer){
        let text = AppStrings.Auth.terms
        let termsRange = (text as NSString).range(of: "Terms & Conditions")
        let privacyRange = (text as NSString).range(of: "Privacy\nPolicy")
        let cancelationRange = (text as NSString).range(of: "Cancelation & Refund Policy")
        
        let location = gesture.location(in: termsLabel)
        let textStorage = NSTextStorage(attributedString: termsLabel.attributedText!)
        let layoutManager = NSLayoutManager()
        let textContainer = NSTextContainer(size: termsLabel.bounds.size)
        
        layoutManager.addTextContainer(textContainer)
        textStorage.addLayoutManager(layoutManager)
        
        textContainer.lineFragmentPadding = 0.0
        textContainer.lineBreakMode = termsLabel.lineBreakMode
        textContainer.maximumNumberOfLines = termsLabel.numberOfLines
        
        let index = layoutManager.characterIndex(for: location, in: textContainer, fractionOfDistanceBetweenInsertionPoints: nil)
        
        if NSLocationInRange(index, termsRange) {
            openURL(URLs.termsUrl)
        } else if NSLocationInRange(index, privacyRange) {
            openURL(URLs.privacyUrl)
        }else if NSLocationInRange(index, cancelationRange) {
            openURL(URLs.cancellaionPolicyUrl)
        }
    }
}

extension MobileNumberViewController{
    @objc override func dismissKeyboard(){
        super.dismissKeyboard()
        if mobileNumberTextField.text?.count ?? 0 == 4{
            mobileNumberTextField.text = ""
            mobileNumberTextField.layer.borderColor = ColorManager.secondaryBackgroundColor.cgColor
            mobileNumberTextField.tag = 0
        }
    }
    override func moveViewForKeyboard(yOffset: CGFloat) {
        signInButton.transform = CGAffineTransform(translationX: 0, y: yOffset)
        TermsStackView.transform = CGAffineTransform(translationX: 0, y: yOffset + 3)
    }
}

