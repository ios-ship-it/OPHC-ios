//
//  IconTextField.swift
//  OPHC
//
//  Created by ADMIN on 04/03/26.
//

// IconTextField.swift
import SwiftUI

struct IconTextField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    var isSecure: Bool = false
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.gray)
                .frame(width: 24)
            
            if isSecure {
                SecureField(placeholder, text: $text)
                    .autocapitalization(.none)
            } else {
                TextField(placeholder, text: $text)
                    .keyboardType(keyboardType)
                    .autocapitalization(keyboardType == .default ? .words : .none)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

struct PhoneTextField: View {
    @Binding var phoneNumber: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "phone.fill")
                .foregroundColor(.gray)
                .frame(width: 24)
            
            Text("+91")
                .foregroundColor(.gray)
            
            TextField("Enter mobile number", text: $phoneNumber)
                .keyboardType(.numberPad)
            
            if !phoneNumber.isEmpty {
                Image(systemName: phoneNumber.count == 10 ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(phoneNumber.count == 10 ? .green : .red)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

struct AadhaarTextField: View {
    @Binding var aadhaarNumber: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "creditcard.fill")
                .foregroundColor(.gray)
                .frame(width: 24)
            
            TextField("Enter Aadhaar number", text: $aadhaarNumber)
                .keyboardType(.numberPad)
            
            if !aadhaarNumber.isEmpty {
                Image(systemName: aadhaarNumber.count == 12 ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(aadhaarNumber.count == 12 ? .green : .red)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

struct DOBTextField: View {
    @Binding var dateOfBirth: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "calendar")
                .foregroundColor(.gray)
                .frame(width: 24)
            
            TextField("DD/MM/YY", text: $dateOfBirth)
                .keyboardType(.numberPad)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}
