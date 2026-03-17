//
//  AppRootManager.swift
//  OPHC
//
//  Created by ADMIN on 26/02/26.
//

// AppRootManager.swift
import SwiftUI
import Combine

enum AppState {
    case splash
    case content
    case login
    case splash_findInfo
    case splash_chooseInfo
    case splash_appointment
    case signup
    case verify
    case terms
    case privacy
    case profile
    case update_profile
}

class AppRootManager: ObservableObject {
    
    @Published var phoneNumber = ""
    @Published var tempOTP = ""
    @Published var isFrom = ""
    
    static let shared = AppRootManager()
    
    @Published var currentState: AppState = .splash
    @Published var lastState: AppState = .splash
    
    //private init() {}
    
    func navigateToContent() {
        currentState = .content
    }
    
    func navigateToLogin() {
        currentState = .login
    }
    
    func resetToSplash() {
        currentState = .splash
    }
    
    func navigateToFindInfo() {
        currentState = .splash_findInfo
    }
    
    func navigateToChooseInfo() {
        currentState = .splash_chooseInfo
    }
    
    func navigateToAppointment() {
        currentState = .splash_appointment
    }
    
    func navigateToVerifyOtp(phone: String, otp: String, isFrom: String) {
        self.phoneNumber = phone
        self.tempOTP = otp
        self.isFrom = isFrom
        self.currentState = .verify
    }
    
    func navigateToSignup() {
        currentState = .signup
    }
    
    func navigateToTerms() {
        currentState = .terms
    }
    
    func navigateToPrivacy() {
        currentState = .privacy
    }
    
    func navigateToProfile() {
        currentState = .profile
    }
    
    func navigateToUpdateProfile() {
        currentState = .update_profile
    }
    
    func getLastView(){
        lastState = .signup
    }
    
    
}
