//
//  UserModel.swift
//  OPHC
//
//  Created by ADMIN on 04/03/26.
//

// Models/UserModel.swift
import Foundation

struct User {
    let fullName: String
    let email: String
    let phoneNumber: String
    let whatsAppNumber: String
    let agreedToTerms: Bool
}

struct RegisterRequest {
    let fullName: String
    let email: String
    let phoneNumber: String
    let whatsAppNumber: String
    let agreedToTerms: Bool
    
    func validate() -> RegisterValidationResult {
        var errors: [RegisterError] = []
        
        if fullName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.fullNameRequired)
        }
        
        if email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.emailRequired)
        } else if !isValidEmail(email) {
            errors.append(.invalidEmail)
        }
        
        if phoneNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.phoneNumberRequired)
        } else if !isValidPhoneNumber(phoneNumber) {
            errors.append(.invalidPhoneNumber)
        }
        
        if whatsAppNumber.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.whatsAppNumberRequired)
        } else if !isValidPhoneNumber(whatsAppNumber) {
            errors.append(.invalidWhatsAppNumber)
        }
        
        if !agreedToTerms {
            errors.append(.termsNotAgreed)
        }
        
        return RegisterValidationResult(isValid: errors.isEmpty, errors: errors)
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: email)
    }
    
    private func isValidPhoneNumber(_ phoneNumber: String) -> Bool {
        let phoneRegEx = "^[0-9+\\-\\s]{10,}$"
        let phonePred = NSPredicate(format:"SELF MATCHES %@", phoneRegEx)
        return phonePred.evaluate(with: phoneNumber)
    }
}

struct RegisterValidationResult {
    let isValid: Bool
    let errors: [RegisterError]
}

enum RegisterError: LocalizedError {
    case fullNameRequired
    case emailRequired
    case invalidEmail
    case phoneNumberRequired
    case invalidPhoneNumber
    case whatsAppNumberRequired
    case invalidWhatsAppNumber
    case termsNotAgreed
    
    var errorDescription: String? {
        switch self {
        case .fullNameRequired:
            return "Full name is required"
        case .emailRequired:
            return "Email address is required"
        case .invalidEmail:
            return "Please enter a valid email address"
        case .phoneNumberRequired:
            return "Phone number is required"
        case .invalidPhoneNumber:
            return "Please enter a valid phone number"
        case .whatsAppNumberRequired:
            return "WhatsApp number is required"
        case .invalidWhatsAppNumber:
            return "Please enter a valid WhatsApp number"
        case .termsNotAgreed:
            return "You must agree to the terms and conditions"
        }
    }
}

// Update RegisterServiceProtocol
protocol RegisterServiceProtocol {
    func sendOTP(request: RegisterRequest) async throws -> OTPResponseData
}

// Update RegisterService class
class RegisterService: RegisterServiceProtocol {
    private let apiService = RegistrationAPIService()
    
    func sendOTP(request: RegisterRequest) async throws -> OTPResponseData {
        // Call actual API
        return try await apiService.sendOTP(request: request)
    }
}
