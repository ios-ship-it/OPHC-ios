//
//  ProfileCreationViewModel.swift
//  OPHC
//
//  Created by ADMIN on 12/03/26.
//

// ProfileCreationViewModel.swift
import Foundation
import SwiftUI
import Combine

class ProfileCreationViewModel: ObservableObject {
    @EnvironmentObject private var appRootManager: AppRootManager
    @Published var userProfile = UserProfileModel()
    @Published var medicalReports: [UserMedicalReport] = []
    @Published var isUploading = false
    @Published var uploadProgress: Double = 0.0
    @Published var showError = false
    @Published var errorMessage = ""
    @Published var showSuccess = false
    @Published var successMessage = ""
    @Published var currentPage = 1 // 1 for P1, 2 for P2, 3 for UpdateProfile
    
    private var cancellables = Set<AnyCancellable>()
    private let userDefaultsKey = "savedUserProfile"
    
    // MARK: - Computed Properties
    var canSubmitProfile: Bool {
        return userProfile.isFormValid
    }
    
    var hasProfileData: Bool {
        return !userProfile.fullName.isEmpty
    }
    
    // MARK: - Profile Methods
    func submitProfile() {
        if canSubmitProfile {
            saveProfile()
            currentPage = 2
        } else {
            showError(message: "Please fill all fields correctly")
        }
    }
    
    func saveProfile() {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(userProfile)
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        } catch {
            print("Error saving profile: \(error)")
        }
    }
    
    func loadProfile() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey) else { return }
        
        do {
            let decoder = JSONDecoder()
            userProfile = try decoder.decode(UserProfileModel.self, from: data)
            medicalReports = userProfile.medicalReports
        } catch {
            print("Error loading profile: \(error)")
        }
    }
    
    func updateProfile(updatedProfile: UserProfileModel) {
        userProfile = updatedProfile
        userProfile.medicalReports = medicalReports
        saveProfile()
        showSuccess(message: "Profile updated successfully!")
    }
    
    func navigateToUpdateProfile() {
        loadProfile()
        currentPage = 3
    }
    
    // MARK: - Report Methods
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
            
            // Save reports to profile
            self.userProfile.medicalReports = self.medicalReports
            self.saveProfile()
            
            self.isUploading = false
            self.showSuccess(message: "Profile and reports uploaded successfully!")
            
            // Navigate to update profile after success
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.navigateToUpdateProfile()
            }
        }
    }
    
    func addMedicalReport(_ report: UserMedicalReport) {
        medicalReports.append(report)
    }
    
    func removeMedicalReport(at index: Int) {
        guard index < medicalReports.count else { return }
        medicalReports.remove(at: index)
    }
    
    // MARK: - Navigation
    func onBack(){
        //appRootManager.currentState = .login
    }
    func goBack() {
        /*if currentPage > 1 {
            currentPage -= 1
        }*/
        //appRootManager.currentState = .login
    }
    
    func goToHome() {
        currentPage = 1
        userProfile = UserProfileModel()
        medicalReports.removeAll()
    }
    
    // MARK: - Helper Methods
    private func showError(message: String) {
        errorMessage = message
        showError = true
    }
    
    private func showSuccess(message: String) {
        successMessage = message
        showSuccess = true
    }
}
