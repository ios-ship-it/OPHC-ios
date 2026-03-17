//
//  RegisterView.swift
//  OPHC
//
//  Created by ADMIN on 04/03/26.
//

// Views/RegisterView.swift
import SwiftUI
import Combine

struct RegisterView: View {
    @EnvironmentObject private var appRootManager: AppRootManager
    @StateObject private var viewModel = RegisterViewModel()
    @Environment(\.dismiss) private var dismiss
    @FocusState private var focusedField: Field?
    @State private var currentTime = Date()
    
    
    enum Field {
        case fullName, email, phoneNumber, whatsAppNumber
    }
    
    // Timer for status bar time
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Background
                Color(.systemBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        
                        
                        // Header
                        HeaderView()
                        
                        // Form Fields
                        FormView()
                                                
                        // Checkboxes
                        //CheckBoxView()
                        
                    }
                }
            }
            
            
        }
    }
    
    struct HeaderView: View {
        var body: some View {
            
            HStack{
                Spacer()
                Text("Register")
                    .font(.system(size: 34, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.horizontal)
                    .padding(.top, 10)
                Spacer()
            }
            
        }
        
    }
    
    struct FormView: View {
        
        @EnvironmentObject private var appRootManager: AppRootManager
        @StateObject private var viewModel = RegisterViewModel()
        @FocusState private var focusedField: Field?
        @Environment(\.dismiss) private var dismiss
        
        var body: some View {
            VStack{
                VStack(spacing: 20) {
                    // Full Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Full Name")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                        
                        TextField("Enter full name", text: $viewModel.fullName)
                            .font(.system(size: 16))
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(!viewModel.isFullNameValid ? Color.red : Color.gray.opacity(0.3), lineWidth: 1)
                            )
                            .textContentType(.name)
                            .autocapitalization(.words)
                            .focused($focusedField, equals: .fullName)
                    }
                    
                    // Email Address
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email Address")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                        
                        TextField("Enter email address", text: $viewModel.email)
                            .font(.system(size: 16))
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(!viewModel.isEmailValid ? Color.red : Color.gray.opacity(0.3), lineWidth: 1)
                            )
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .focused($focusedField, equals: .email)
                    }
                    
                    // Phone Number
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Phone number")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                        
                        TextField("Enter phone number", text: $viewModel.phoneNumber)
                            .font(.system(size: 16))
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(!viewModel.isPhoneNumberValid ? Color.red : Color.gray.opacity(0.3), lineWidth: 1)
                            )
                            .textContentType(.telephoneNumber)
                            .keyboardType(.phonePad)
                            .focused($focusedField, equals: .phoneNumber)
                    }
                    
                    // WhatsApp Number
                    VStack(alignment: .leading, spacing: 8) {
                        Text("WhatsApp number")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.primary)
                        
                        TextField("Enter whatsapp number", text: $viewModel.whatsAppNumber)
                            .font(.system(size: 16))
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(!viewModel.isWhatsAppNumberValid ? Color.red : Color.gray.opacity(0.3), lineWidth: 1)
                            )
                            .textContentType(.telephoneNumber)
                            .keyboardType(.phonePad)
                            .focused($focusedField, equals: .whatsAppNumber)
                            .disabled(viewModel.sameAsMobileNumber)
                            .opacity(viewModel.sameAsMobileNumber ? 0.6 : 1)
                    }
                }
                .padding(.horizontal)
                .padding(.bottom,20)
                ///////////
                VStack(spacing: 16) {
                    // Same as mobile number
                    Button(action: {
                        viewModel.sameAsMobileNumber.toggle()
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: viewModel.sameAsMobileNumber ? "checkmark.square.fill" : "square")
                                .foregroundColor(viewModel.sameAsMobileNumber ? .blue : .gray)
                                .font(.system(size: 20))
                            
                            Text("Same as mobile number")
                                .font(.system(size: 16))
                                .foregroundColor(.primary)
                            
                            Spacer()
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.leading, 5)
                    
                    // Terms agreement
                    HStack(spacing: 0){
                        Button(action: {
                            viewModel.agreedToTerms.toggle()
                        }) {
                            
                            Image(systemName: viewModel.agreedToTerms ? "checkmark.square.fill" : "square")
                                .foregroundColor(viewModel.agreedToTerms ? .blue : .gray)
                                .font(.system(size: 20))
                                .padding(.horizontal,5)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.trailing)
                        
                                Text("I agree to all the ")
                                    .font(.system(size: 16))
                                    .foregroundColor(.primary)
                                
                                Button("Terms") {
                                    //viewModel.showTermsPage = true
                                    UserDefaults.standard.setValue("1", forKeyPath: "FROM_REGISTER")
                                    UserDefaults.standard.synchronize()
                                    appRootManager.currentState = .terms
                                }
                                .font(.system(size: 16))
                                .foregroundColor(.blue)
                                .underline()
                                
                                Text(" and ")
                                    .font(.system(size: 16))
                                    .foregroundColor(.primary)
                                
                                Button("Privacy Policies") {
                                    //viewModel.showPrivacyPage = true
                                    appRootManager.currentState = .privacy
                                }
                                .font(.system(size: 16))
                                .foregroundColor(.blue)
                                .underline()
                            }
                        
                        
                        
                    //}
                    
                }
                .padding(.horizontal)
                
                
                // Validation errors (if any)
                if !viewModel.isFullNameValid || !viewModel.isEmailValid || !viewModel.isPhoneNumberValid || !viewModel.isWhatsAppNumberValid {
                    VStack(alignment: .leading, spacing: 4) {
                        if !viewModel.isFullNameValid {
                            Text("• Full name is required")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        if !viewModel.isEmailValid && !viewModel.email.isEmpty {
                            Text("• Valid email is required")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        if !viewModel.isPhoneNumberValid && !viewModel.phoneNumber.isEmpty {
                            Text("• Valid phone number is required")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        if !viewModel.isWhatsAppNumberValid && !viewModel.whatsAppNumber.isEmpty {
                            Text("• Valid WhatsApp number is required")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                }
                
                Spacer(minLength: 20)
                
                // Send OTP Button
                Button(action: {
                    Task {
                        await viewModel.sendOTP()
                    }
                }) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 25)
                        //.fill(viewModel.isFormValid ? Color.blue : Color.gray.opacity(0.5))
                            .fill(
                                Color.init(hex: "579752")
                            )
                            .frame(height: 50)
                        
                        if viewModel.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text("Send OTP")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                        }
                    }
                }
                .disabled(!viewModel.isFormValid || viewModel.isLoading)
                .padding(.horizontal)
                
                // Login Link
                HStack(spacing: 4) {
                    Text("Already have an account?")
                        .font(.system(size: 15))
                        .foregroundColor(.secondary)
                    
                    Button("Login") {
                        //dismiss()
                        appRootManager.currentState = .login
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.blue)
                }
                .padding(.top, 16)
                .padding(.bottom, 20)
                
                ///////
            }
            // Terms Page Navigation
                .navigationDestination(isPresented: $viewModel.showTermsPage) {
                    TermsPage()
                }
                
                // Privacy Policies Page Navigation
                .navigationDestination(isPresented: $viewModel.showPrivacyPage) {
                    PrivacyPoliciesPage()
                }
//            .navigationDestination(isPresented: $viewModel.navigateToOTP) {
//                VerifyCodeView(phoneNumber: viewModel.phoneNumber)
//            }
            .navigationBarHidden(true)
            .alert("Error", isPresented: $viewModel.showError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.errorMessage ?? "An unknown error occurred")
            }
            .alert("OTP Sent", isPresented: $viewModel.otpSent) {
                Button("OK", role: .cancel) {
                    // Navigate to OTP verification screen
                    //self.viewModel.navigateToOTP = true
                    let tempOTP = String(describing: UserDefaults.standard.value(forKeyPath: "tempToken")!)
                    appRootManager.navigateToVerifyOtp(
                        phone: self.viewModel.phoneNumber,
                        otp: tempOTP,
                        isFrom: "2"
                    )
                }
            } message: {
                Text("An OTP has been sent to your phone number")
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                }
            }
            .onTapGesture {
                focusedField = nil
            }
            
        }
        
    }
    
    /*struct CheckBoxView: View {
        
        @StateObject private var viewModel = RegisterViewModel()
        
        @Environment(\.dismiss) private var dismiss
        
        var body: some View {
            
            VStack(spacing: 16) {
                // Same as mobile number
                
                VStack(spacing: 16) {
                    // Same as mobile number
                    Button(action: {
                        viewModel.sameAsMobileNumber.toggle()
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: viewModel.sameAsMobileNumber ? "checkmark.square.fill" : "square")
                                .foregroundColor(viewModel.sameAsMobileNumber ? .blue : .gray)
                                .font(.system(size: 20))
                            
                            Text("Same as mobile number")
                                .font(.system(size: 16))
                                .foregroundColor(.primary)
                            
                            Spacer()
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    // Terms agreement
                    Button(action: {
                        viewModel.agreedToTerms.toggle()
                    }) {
                        HStack(spacing: 12) {
                            Image(systemName: viewModel.agreedToTerms ? "checkmark.square.fill" : "square")
                                .foregroundColor(viewModel.agreedToTerms ? .blue : .gray)
                                .font(.system(size: 20))
                            
                            Text("I agree to all the ")
                                .font(.system(size: 16))
                                .foregroundColor(.primary) +
                            Text("Terms")
                                .font(.system(size: 16))
                                .foregroundColor(.blue)
                                .underline()
                                .onTapGesture {
                                            // Navigate to Terms page
                                            viewModel.showTermsPage = true
                                        } +
                            Text(" and ")
                                .font(.system(size: 16))
                                .foregroundColor(.primary) +
                            Text("Privacy Policies")
                                .font(.system(size: 16))
                                .foregroundColor(.blue)
                                .underline()
                                .onTapGesture {
                                            // Navigate to Privacy Policies page
                                            viewModel.showPrivacyPage = true
                                        }
                            
                            Spacer()
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.horizontal)
                
            }
        }
    }
    */
    
    private func timeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm"
        return formatter.string(from: date)
    }
}

// MARK: - Preview
struct RegisterView_Previews: PreviewProvider {
    static var previews: some View {
        RegisterView()
    }
}
