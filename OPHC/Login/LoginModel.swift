//
//  LoginModel.swift
//  OPHC
//
//  Created by ADMIN on 26/02/26.
//

// Models/LoginModel.swift
import Foundation

struct LoginModel: Codable {
    var phoneNumber: String
    var password: String
    var rememberMe: Bool
    
    init(phoneNumber: String = "", password: String = "", rememberMe: Bool = false) {
        self.phoneNumber = phoneNumber
        self.password = password
        self.rememberMe = rememberMe
    }
}

struct ValidationError {
    var phoneNumber: String?
    var password: String?
    
    var isValid: Bool {
        return phoneNumber == nil && password == nil
    }
}

// MARK: - API Response Models
struct LoginOTPResponse: Codable {
    let success: Bool
    let message: String
    let data: OTPData
}

struct OTPData: Codable {
    let tempToken: String
    let expiresIn: Int
    let otpId: String
    let otp: String
}

// Models/UserModel.swift
import Foundation

struct UserModel: Codable {
    let id: String
    let phoneNumber: String
    let name: String?
    let email: String?
    let profileImage: String?
    
    init(id: String, phoneNumber: String, name: String? = nil, email: String? = nil, profileImage: String? = nil) {
        self.id = id
        self.phoneNumber = phoneNumber
        self.name = name
        self.email = email
        self.profileImage = profileImage
    }
}
