//
//  SignInModel.swift
//  DTC
//
//  Created by Jithin Kamatham on 05/09/25.
//

import Foundation

struct SignInModel : Codable{
    var driverId : String
    var password : String
}

struct SignInResponseModel : Codable{
    var success: Bool
    var message: String?
    var data: UserProfile?
    var token: String?
    var sessionId: String?
    var startTime: String?
    var status: String?
    var chargerId: String?
    var locationId: String?
}
