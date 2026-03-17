//
//  VerifyCodeModel.swift
//  Xaltrust
//
//  Created by MacMini on 12/12/25.
//

// VerifyOTPModels.swift
// VerifyCodeModel.swift
import Foundation

struct VerifyCodeData {
    var code: [String] = Array(repeating: "", count: 6)
    var timerSeconds: Int = 60
    var canResend: Bool = false
    
    var isCodeComplete: Bool {
        code.allSatisfy { !$0.isEmpty }
    }
    
    var joinedCode: String {
        code.joined()
    }
    
    var isCodeValid: Bool {
        joinedCode.count == 6 && joinedCode.allSatisfy { $0.isNumber }
    }
    
    var formattedTimer: String {
        let minutes = timerSeconds / 60
        let seconds = timerSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct VerifyOTPRequest: Codable {
    let userOtp: String
    let tempToken: String
}

struct VerifyOTPResponse: Codable {
    let success: Bool
    let message: String
    let token: String?
    let sessionId: String?
    let isNewUser: Bool?
    let user: VerifyOTPUserData?
}

struct VerifyOTPUserData: Codable {
    let _id: String?
    let mobile: String?
    let email: String?
    let name: String?
    let whatsAppNumber: String?
    let role: String?
    let isVerified: Bool?
}

struct VerifyOTPUser: Codable {
    let userId: String
    let phone: String
    let isPhoneVerified: Bool
    let isNewUser: Bool
}
