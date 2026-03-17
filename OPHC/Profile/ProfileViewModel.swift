// ProfileViewModel.swift
import Foundation
import SwiftUI
import Combine

class ProfileViewModel: ObservableObject {
    @Published var profile = ProfileModel()
    @Published var medicalReports: [MedicalReport] = []
    @Published var isUploading = false
    @Published var uploadProgress: Double = 0.0
    @Published var showError = false
    @Published var errorMessage = ""
    @Published var showSuccess = false
    @Published var successMessage = ""
    @Published var currentPage = 1 // 1 for P1, 2 for P2
    
    
    private var cancellables = Set<AnyCancellable>()
    
    @Published var isFirstView = false
    
    @Published var fullName: String = ""
    @Published var sex: String = ""
    @Published var dateOfBirth: String = ""
    @Published var phoneNumber: String = ""
    @Published var aadhaarNumber: String = ""
    @Published var agreedToTerms = false
    
    // Validation helpers
    var isPhoneNumberValid: Bool {
        let phoneRegex = "^[0-9]{10}$"
        let phonePredicate = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phonePredicate.evaluate(with: phoneNumber)
    }
    
    var isAadhaarNumberValid: Bool {
        let aadhaarRegex = "^[0-9]{12}$"
        let aadhaarPredicate = NSPredicate(format: "SELF MATCHES %@", aadhaarRegex)
        return aadhaarPredicate.evaluate(with: aadhaarNumber)
    }
    
    var isTermsClicked: Bool {
        
        return agreedToTerms
        
    }
    
    var isFormValid: Bool {
        return !fullName.isEmpty &&
               !sex.isEmpty &&
               //!dateOfBirth.isEmpty &&
               isPhoneNumberValid &&
               isAadhaarNumberValid &&
               isTermsClicked
    }
    
    var canSubmitProfile: Bool {
        print("continue btn is enabled:-",isFormValid)
        return isFormValid
        
    }
    
    
    
    func submitProfile() {
        // Validate and move to P2
        if canSubmitProfile {
            currentPage = 2
        } else {
            showError(message: "Please fill all fields correctly")
        }
    }
    
    func uploadReports() {
        isUploading = true
        uploadProgress = 0.0
        
        // Simulate upload progress
        Timer.publish(every: 0.1, on: .main, in: .common)
            .autoconnect()
            .prefix(while: { _ in self.uploadProgress < 1.0 })
            .sink { _ in
                self.uploadProgress += 0.1
            } receiveValue: { _ in }
            .store(in: &cancellables)
        
        // Simulate completion
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
            guard let self = self else { return }
            self.isUploading = false
            self.showSuccess(message: "Profile and reports uploaded successfully!")
            
            // Reset after success
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.currentPage = 1
                self.profile = ProfileModel()
                self.medicalReports.removeAll()
            }
        }
    }
    
    func addMedicalReport(_ report: MedicalReport) {
        medicalReports.append(report)
    }
    
    func removeMedicalReport(at index: Int) {
        guard index < medicalReports.count else { return }
        medicalReports.remove(at: index)
    }
    
    private func showError(message: String) {
        errorMessage = message
        showError = true
    }
    
    private func showSuccess(message: String) {
        successMessage = message
        showSuccess = true
    }
}
