//
//  LoginViewModel.swift
//  DTC
//
//  Created by Jithin Kamatham on 05/09/25.
//

import Foundation

protocol LoginViewModelInterface{
    func loginWith(details : SignInModel,completion : @escaping (Result<SignInResponseModel,Error>)->Void)
}

class LoginViewModel : LoginViewModelInterface{
    var networkManager : NetworkManagerProtocol
    
    init(networkManager: NetworkManagerProtocol) {
        self.networkManager = networkManager
    }
    
    func loginWith(details : SignInModel,completion : @escaping (Result<SignInResponseModel,Error>)->Void){
        let url = URLs.loginUrl
        let body : [String : Any] = ["driverId" : details.driverId,
                                     "password" : details.password]
        if let request = networkManager.createRequest(urlString: url, method: .post, body: body, encoding: .json, headers: nil){
            networkManager.request(request, decodeTo: SignInResponseModel.self) { result in
                completion(result)
            }
        }
    }
}
