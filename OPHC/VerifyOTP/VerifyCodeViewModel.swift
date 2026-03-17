

// VerifyCodeViewModel.swift
import Foundation
import Combine



class VerifyCodeViewModel: ObservableObject {
    @Published var verifyCodeData = VerifyCodeData()
    @Published var isLoading = false
    @Published var showAlert = false
    @Published var alertMessage = ""
    @Published var isVerificationSuccessful = false
    @Published var isResending = false
    
    @Published var shouldNavigateToCreatePassword = false
    @Published var shouldNavigateToDashboard = false
    @Published var showPriceDiscovery = false
    @Published var authToken: String = ""
    @Published var userData: VerifyOTPUser?
    
    @Published var navigateToOwnerPropertyList = false
    
    var tempToken: String = ""
    
    //@Published var isFrom:String = ""
    
    // Store phone number from login
    var phoneNumber: String = ""
    var isFrom: String = ""
    
    var email: String = ""
    var phone: String = ""
    var f_name: String = ""
    var l_name: String = ""
    var role: String = ""
    
    private var timer: Timer?
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        startTimer()
    }
    
    deinit {
        stopTimer()
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.verifyCodeData.timerSeconds > 0 {
                self.verifyCodeData.timerSeconds -= 1
                
                if self.verifyCodeData.timerSeconds == 0 {
                    self.verifyCodeData.canResend = true
                    self.stopTimer()
                }
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    // MARK: - API Functions
    
    func verifyCode() {
            guard verifyCodeData.isCodeValid else {
                alertMessage = "Please enter a valid 6-digit OTP"
                showAlert = true
                return
            }
            
            isLoading = true
            
            let otpCode = verifyCodeData.joinedCode
            
            VerifyOTPAPIService.shared.verifyOTP(userOtp: otpCode, tempToken: tempToken)
                .sink { [weak self] completion in
                    self?.isLoading = false
                    
                    switch completion {
                    case .finished:
                        break
                    case .failure(let error):
                        self?.alertMessage = error.localizedDescription
                        self?.showAlert = true
                        self?.isVerificationSuccessful = false
                    }
                } receiveValue: { [weak self] response in
                    self?.handleVerifyOTPResponse(response)
                }
                .store(in: &cancellables)
        }
    
    func verifyCodeByRegister() {
        verifyCode()
    }
    
    func resendCode() {
        isResending = true
                
                // Implement resend OTP API call here
                // This should call your resend OTP endpoint
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
                    self?.isResending = false
                    self?.resetTimer()
                    self?.alertMessage = "OTP resent successfully"
                    self?.showAlert = true
                }
    }
    
    func resendCodeByRegister() {
        resendCode() // Same for registration
    }
    
    private func handleVerifyOTPResponse(_ response: VerifyOTPResponse) {
            if response.success {
                // Save token
                if let token = response.token {
                    self.authToken = token
                    saveAuthToken(token)
                }
                
                // Save user data
                if let user = response.user {
                    self.userData = VerifyOTPUser(
                        userId: user._id ?? "",
                        phone: user.mobile ?? "",
                        isPhoneVerified: user.isVerified ?? false,
                        isNewUser: response.isNewUser ?? true
                    )
                }
                
                self.alertMessage = response.message
                self.isVerificationSuccessful = true
            } else {
                self.alertMessage = response.message
                self.isVerificationSuccessful = false
            }
            
            self.showAlert = true
        }
    
    // MARK: - Helper Methods
    
    private func saveAuthToken(_ token: String?) {
            guard let token = token, !token.isEmpty else { return }
            
            // Save to UserDefaults (for demo)
            UserDefaults.standard.set(token, forKey: "authToken")
            
            // For production, use Keychain
            // KeychainHelper.shared.save(token, forKey: "authToken")
            
            // Also save user info if available
            if let user = userData {
                let encoder = JSONEncoder()
                if let encoded = try? encoder.encode(user) {
                    UserDefaults.standard.set(encoded, forKey: "userData")
                }
            }
        }
    
    func resetCodeFields() {
        verifyCodeData.code = Array(repeating: "", count: 6)
    }
    
    func updateCode(at index: Int, with value: String) {
        guard index >= 0 && index < verifyCodeData.code.count else { return }
        
        let filteredValue = value.filter { $0.isNumber }
        if filteredValue.count <= 1 {
            verifyCodeData.code[index] = filteredValue
        }
    }
    
    // Function to set phone number from login
    func setPhoneNumber(_ phone: String,isFrom:String) {
        self.phoneNumber = phone
        self.isFrom = isFrom
    }
    
    // Function to set phone number from login
        func setPhoneNumber(_ phone: String, isFrom: String, tempToken: String = "") {
            self.phoneNumber = phone
            self.isFrom = isFrom
            self.tempToken = tempToken
            print("self.phoneNumber: \(self.phoneNumber)","self.isFrom: \(self.isFrom)","self.tempToken: \(self.tempToken)")
        }
        
        func resetTimer() {
            stopTimer()
            verifyCodeData.timerSeconds = 60
            verifyCodeData.canResend = false
            startTimer()
        }
    
}
