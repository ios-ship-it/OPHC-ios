//
//  ProfileModel.swift
//  OPHC
//
//  Created by ADMIN on 12/03/26.
//

// UserProfileModel.swift
import Foundation
import SwiftUI

struct UserProfileModel: Codable {
    var fullName: String = ""
    var sex: String = ""
    var dateOfBirth: String = ""
    var phoneNumber: String = ""
    var aadhaarNumber: String = ""
    var profileImageData: Data?
    var medicalReports: [UserMedicalReport] = []
    
    // Computed property to get UIImage from data
    var profileImage: UIImage? {
        get {
            guard let data = profileImageData else { return nil }
            return UIImage(data: data)
        }
        set {
            profileImageData = newValue?.jpegData(compressionQuality: 0.7)
        }
    }
    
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
    
    var isFormValid: Bool {
        return !fullName.isEmpty &&
               !sex.isEmpty &&
               !dateOfBirth.isEmpty &&
               isPhoneNumberValid &&
               isAadhaarNumberValid
    }
    
    // Format date for display
    var formattedDateOfBirth: String {
        return dateOfBirth
    }
    
    // Format phone for display
    var formattedPhoneNumber: String {
        return "+91 \(phoneNumber)"
    }
    
    // Format Aadhaar for display with spaces
    var formattedAadhaarNumber: String {
        let cleaned = aadhaarNumber.replacingOccurrences(of: " ", with: "")
        var result = ""
        for (index, character) in cleaned.enumerated() {
            if index > 0 && index % 4 == 0 {
                result += " "
            }
            result += String(character)
        }
        return result
    }
}

// UserMedicalReport.swift
import Foundation
import SwiftUI

struct UserMedicalReport: Identifiable, Codable {
    let id = UUID()
    var fileName: String
    var fileSize: Double
    var fileData: Data?
    var fileType: String
    var uploadDate: Date = Date()
    
    enum CodingKeys: String, CodingKey {
        case fileName, fileSize, fileType, uploadDate
    }
    
    var formattedFileSize: String {
        return String(format: "%.1f MB", fileSize)
    }
    
    var fileIcon: String {
        switch fileType.lowercased() {
        case "pdf":
            return "doc.fill"
        case "jpg", "jpeg", "png":
            return "photo.fill"
        default:
            return "doc.fill"
        }
    }
    
    var fileColor: Color {
        switch fileType.lowercased() {
        case "pdf":
            return .red
        case "jpg", "jpeg", "png":
            return .green
        default:
            return .blue
        }
    }
}
