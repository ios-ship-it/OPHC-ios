//
//  RegisterViewModel.swift
//  OPHC
//
//  Created by ADMIN on 04/03/26.
//

// ViewModels/RegisterViewModel.swift
import SwiftUI
import Combine

@MainActor
class RegisterViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var fullName = "" // Default value from design
    @Published var email = ""
    @Published var phoneNumber = ""
    @Published var whatsAppNumber = ""
    @Published var sameAsMobileNumber = false
    @Published var agreedToTerms = false
    
    @Published var showTermsPage = false
    @Published var showPrivacyPage = false
    
    @Published var isLoading = false
    @Published var showError = false
    @Published var errorMessage: String?
    @Published var otpSent = false
    
    // MARK: - Private Properties
    private let registerService: RegisterServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Validation States
    @Published var isFullNameValid = true
    @Published var isEmailValid = true
    @Published var isPhoneNumberValid = true
    @Published var isWhatsAppNumberValid = true
    
    // Navigation
    @Published var navigateToOTP = false
    
    @Published var cooldownSeconds = 0
    @Published var isOnCooldown = false
    private var cooldownTimer: Timer?
    
    var isFormValid: Bool {
        !fullName.isEmpty &&
        !email.isEmpty &&
        !phoneNumber.isEmpty &&
        !whatsAppNumber.isEmpty &&
        isValidEmail(email) &&
        isValidPhoneNumber(phoneNumber) &&
        isValidPhoneNumber(whatsAppNumber) &&
        agreedToTerms
    }
    
    // MARK: - Initialization
    init(registerService: RegisterServiceProtocol = RegisterService()) {
        self.registerService = registerService
        
        // Real-time validation
        $fullName
                .map { [weak self] name in
                    name.isEmpty || (self?.isValidFullName(name) ?? false)
                }
                .assign(to: &$isFullNameValid)
        
        $email
            .map { [weak self] email in
                email.isEmpty || (self?.isValidEmail(email) ?? false)
            }
            .assign(to: &$isEmailValid)
        
        $phoneNumber
            .map { [weak self] phone in
                phone.isEmpty || (self?.isValidPhoneNumber(phone) ?? false)
            }
            .assign(to: &$isPhoneNumberValid)
        
        $whatsAppNumber
            .map { [weak self] whatsapp in
                whatsapp.isEmpty || (self?.isValidPhoneNumber(whatsapp) ?? false)
            }
            .assign(to: &$isWhatsAppNumberValid)
        
        // Handle "Same as mobile number" toggle
        $sameAsMobileNumber
            .sink { [weak self] isSame in
                if isSame {
                    self?.whatsAppNumber = self?.phoneNumber ?? ""
                }else{
                    self?.whatsAppNumber =  ""
                }
            }
            .store(in: &cancellables)
        
        // Update WhatsApp when phone changes if "same as mobile" is enabled
        $phoneNumber
            .sink { [weak self] phone in
                if self?.sameAsMobileNumber == true {
                    self?.whatsAppNumber = phone
                }
            }
            .store(in: &cancellables)
    }
    
    // Add this helper method to validate full name (no special characters)
    private func isValidFullName(_ name: String) -> Bool {
        // Allow letters, spaces, hyphens, and apostrophes (common in names)
        // Disallow special characters like !@#$%^&*()_+= etc.
        let allowedCharacterSet = CharacterSet.letters
            .union(CharacterSet.whitespaces)
            .union(CharacterSet(charactersIn: "-'"))
        
        let nameCharacterSet = CharacterSet(charactersIn: name)
        return allowedCharacterSet.isSuperset(of: nameCharacterSet) && !name.trimmingCharacters(in: .whitespaces).isEmpty
        
        /*
         // Check minimum length (e.g., at least 2 characters after trimming)
             let trimmedName = name.trimmingCharacters(in: .whitespaces)
             guard trimmedName.count >= 2 else { return false }
             
             // Allow letters, spaces, hyphens, and apostrophes only
             let allowedCharacterSet = CharacterSet.letters
                 .union(CharacterSet.whitespaces)
                 .union(CharacterSet(charactersIn: "-'"))
             
             let nameCharacterSet = CharacterSet(charactersIn: name)
             return allowedCharacterSet.isSuperset(of: nameCharacterSet)
         */
    }
    
    // MARK: - Public Methods
    // Update the sendOTP method in RegisterViewModel
    func sendOTP() async {
            // Don't allow sending if on cooldown
            if isOnCooldown {
                errorMessage = "Please wait \(cooldownSeconds) seconds before requesting a new OTP"
                showError = true
                return
            }
            
            let request = RegisterRequest(
                fullName: fullName,
                email: email,
                phoneNumber: phoneNumber,
                whatsAppNumber: whatsAppNumber,
                agreedToTerms: agreedToTerms
            )
            
            let validation = request.validate()
            
            guard validation.isValid else {
                errorMessage = validation.errors.first?.errorDescription
                showError = true
                return
            }
            
            isLoading = true
            
            do {
                let otpResponse = try await registerService.sendOTP(request: request)
                print("OTP sent successfully")
                print("OTP ID: \(otpResponse.otpId ?? "")")
                print("Temp Token: \(otpResponse.tempToken ?? "")")
                
                if let otp = otpResponse.otp {
                    print("OTP: \(otp)") // For testing only, remove in production
                }
                
                // Store tempToken and otpId if available for verification
                if let tempToken = otpResponse.tempToken {
                    UserDefaults.standard.set(tempToken, forKey: "tempToken")
                }
                if let otpId = otpResponse.otpId {
                    UserDefaults.standard.set(otpId, forKey: "otpId")
                }
                
                otpSent = true
                navigateToOTP = true
                isLoading = false
                
            } catch APIError.otpCooldown(let seconds, let message) {
                // Handle cooldown
                await MainActor.run {
                    self.errorMessage = "\(message). Please wait \(seconds) seconds."
                    self.showError = true
                    self.isLoading = false
                    self.startCooldown(seconds: seconds)
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.showError = true
                    self.isLoading = false
                }
            }
        }
        
        // Add cooldown timer method
        private func startCooldown(seconds: Int) {
            cooldownSeconds = seconds
            isOnCooldown = true
            
            // Invalidate existing timer if any
            cooldownTimer?.invalidate()
            
            // Create new timer
            cooldownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] timer in
                DispatchQueue.main.async {
                    guard let self = self else {
                        timer.invalidate()
                        return
                    }
                    
                    if self.cooldownSeconds > 0 {
                        self.cooldownSeconds -= 1
                    } else {
                        self.isOnCooldown = false
                        timer.invalidate()
                    }
                }
            }
        }
        
        // Clean up timer when view model is deallocated
        deinit {
            cooldownTimer?.invalidate()
        }
    
    
    func clearForm() {
        fullName = "Andrew Smith"
        email = ""
        phoneNumber = ""
        whatsAppNumber = ""
        sameAsMobileNumber = false
        agreedToTerms = false
    }
    
    // MARK: - Private Methods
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
