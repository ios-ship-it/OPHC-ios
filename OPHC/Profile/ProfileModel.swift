// ProfileModel.swift
import Foundation

struct ProfileModel: Codable {
    /*var fullName: String = ""
    var sex: String = ""
    var dateOfBirth: String = ""
    var phoneNumber: String = ""
    var aadhaarNumber: String = ""
    var agreedToTerms = false
    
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
               //!dateOfBirth.isEmpty &&
               isPhoneNumberValid &&
               isAadhaarNumberValid &&
               agreedToTerms
    }*/
}

// MedicalReport.swift
import Foundation

struct MedicalReport: Identifiable {
    let id = UUID()
    var fileName: String
    var fileSize: Double
    var fileData: Data?
    var fileType: String
    
    var formattedFileSize: String {
        return String(format: "%.1f MB", fileSize)
    }
}
