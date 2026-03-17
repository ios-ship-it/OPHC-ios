//
//  LoginViewModel.swift
//  OPHC
//
//  Created by ADMIN on 26/02/26.
//

// ViewModels/LoginViewModel.swift
import Foundation
import Combine

class LoginViewModel: ObservableObject {
    // Published properties
    @Published var phoneNumber = ""
    @Published var password = ""
    @Published var rememberMe = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var validationErrors = ValidationError()
    @Published var isLoggedIn = false
    
    // Navigation
    @Published var navigateToOTP = false
    
    private var cancellables = Set<AnyCancellable>()
    
    @Published var tempToken: String?
    @Published var otpId: String?
    @Published var otp: String?
    
    // Declare apiService and cancellables
    private let apiService = LoginAPIService()
    
    // Computed property
    var isFormValid: Bool {
            return !phoneNumber.isEmpty && validationErrors.phoneNumber == nil
        }
    
    // Validate phone number
    func validatePhoneNumber() {
        let phoneRegex = #"^[\+\d\s\-\(\)]{10,15}$"#
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        
        if phoneNumber.isEmpty {
            validationErrors.phoneNumber = "Phone number is required"
        } else if !phonePredicate.evaluate(with: phoneNumber) {
            validationErrors.phoneNumber = "Please enter a valid phone number"
        } else {
            validationErrors.phoneNumber = nil
        }
    }
    
    // Validate password
    func validatePassword() {
        if password.isEmpty {
            validationErrors.password = "Password is required"
        } else if password.count < 6 {
            validationErrors.password = "Password must be at least 6 characters"
        } else {
            validationErrors.password = nil
        }
    }
    
    // Login function
    func login() {
            validatePhoneNumber()
            
            guard isFormValid else { return }
            
            isLoading = true
            errorMessage = nil
            
            apiService.sendLoginOTP(userName: phoneNumber)
                .sink(receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    switch completion {
                    case .finished:
                        break
                    case .failure(let error):
                        self?.errorMessage = error.localizedDescription
                    }
                }, receiveValue: { [weak self] response in
                    if response.success {
                        self?.tempToken = response.data.tempToken
                        self?.otpId = response.data.otpId
                        self?.otp = response.data.otp
                        self?.navigateToOTP = true
                        print("self?.tempToken:-",self?.tempToken,"self?.otp:-",self?.otp)
                    } else {
                        self?.errorMessage = response.message
                    }
                })
                .store(in: &cancellables)
        }
    
    
    
    
}


