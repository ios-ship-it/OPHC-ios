

import SwiftUI

struct VerifyCodeView: View {
    @EnvironmentObject private var appRootManager: AppRootManager
    @StateObject private var viewModel = VerifyCodeViewModel()
    @Environment(\.presentationMode) var presentationMode
    @FocusState private var focusedField: Int?
    private let codeLength = 6
    @Environment(\.dismiss) private var dismiss
    @State private var otpText = ""
    @State private var autoFillCode = ""
    
    
   
    // Initialize with phone number
    // In VerifyCodeView.swift, update the init method to accept tempToken
    init(phoneNumber: String, isFrom: String, tempToken: String = "") {
        print("from verify code init: \(isFrom)")
        let viewModel = VerifyCodeViewModel()
        //viewModel.setPhoneNumber(AppRootManager.shared.phoneNumber, isFrom: isFrom, tempToken: AppRootManager.shared.tempOTP)
        
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 2) {
                    
                    // Header with Logo
                    headerSection
                    
                    // Code Input Section
                    codeInputSection
                    
                    // Hidden TextFields for OTP auto-fill
                    hiddenOTPFields
                    
                    // Resend Section
                    resendSection
                    
                    // Verify Button
                    verifyButton
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 2)
                .background(
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            dismissKeyboard()
                        }
                )
                
            }
            .navigationBarHidden(true)
            .background(Color(.systemBackground))
            .alert("Verification", isPresented: $viewModel.showAlert) {
                if viewModel.isVerificationSuccessful {
                    Button("Continue", role: .none) {
                        handleVerificationSuccess()
                        //dismiss()
                    }
                } else {
                    Button("OK", role: .cancel) { }
                }
                //Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.alertMessage)
            }
            .onChange(of: autoFillCode) { newValue in
                handleAutoFill(newValue)
            }
            .onChange(of: otpText) { newValue in
                handleOTPInput(newValue)
            }
            .onChange(of: viewModel.verifyCodeData.code) { _ in
                checkAndAutoVerify()
            }
            .onChange(of: viewModel.isVerificationSuccessful) { isSuccessful in
                if isSuccessful {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        handleVerificationSuccess()
                        //handleAutoNavigation()
                        //dismiss()
                    }
                }
            }
            .onAppear {
                self.viewModel.phoneNumber = appRootManager.phoneNumber
                self.viewModel.tempToken = appRootManager.tempOTP
                print("self.phoneNumber: \(self.viewModel.phoneNumber)","self.tempToken: \(self.viewModel.tempToken)","self.isfrom:-")
                prepareForOTPAutoFill()
                // Auto-focus first field
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    focusedField = 0
                }
            }
            
            
        }
        
        
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }
    
    private func dismissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    // MARK: - Header Section
    private var headerSection: some View {
        
        ZStack(alignment: .topLeading) {
            VStack(spacing: 0) {
                // Logo

                
                // Title
                VStack(spacing: 5) {
                    Text("Verify code")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Color(red: 40/255, green: 54/255, blue: 125/255))
                        .padding(.top, 20)
                    
                    Text("We’ve sent an OTP code to your email/phone number")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }
                .padding(.top, 40)
            }
            .frame(maxWidth: .infinity)
            .multilineTextAlignment(.center)
                
            // Back Button
            Button(action: {
                if(viewModel.isFrom == "1"){
                    dismiss()
                }else {
                    appRootManager.currentState = .signup
                }
                
                
            }) {
                Image(systemName: "chevron.left")
                    .font(.title2)
                    .foregroundColor(Color(red: 40/255, green: 54/255, blue: 125/255))
                    .padding()
            }
        }
    }
    
    // MARK: - Code Input Section
    private var codeInputSection: some View {
        VStack(spacing: 16) {
            
            HStack(spacing: 12) {
                ForEach(0..<codeLength, id: \.self) { index in
                    CodeDigitView(
                        digit: viewModel.verifyCodeData.code[index],
                        isFocused: focusedField == index,
                        index: index
                    )
                    .onTapGesture {
                        focusedField = index
                    }
                    
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(.top, 20)
    }
    
    // MARK: - Hidden OTP Fields
    private var hiddenOTPFields: some View {
        Group {
            // Primary OTP auto-fill field (for SMS detection)
            TextField("", text: $autoFillCode)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .frame(width: 0, height: 0)
                .opacity(0)
                .focused($focusedField, equals: -1) // Special focus state for auto-fill
            
            // Individual fields for manual input
            ForEach(0..<codeLength, id: \.self) { index in
                UIKitOTPTextField(text: Binding(
                                get: { viewModel.verifyCodeData.code[index] },
                                set: { newValue in
                                    if !newValue.isEmpty {
                                        handleDigitInput(index: index, newValue: newValue)
                                    }
                                }
                            ), onBackspace: {
                                handleBackspace(index: index)
                            })
                .keyboardType(.numberPad)
                .frame(width: 0, height: 0)
                .opacity(0)
                .focused($focusedField, equals: index)
                .tag(index)
            }
        }
    }
    
    // MARK: - Helper Methods
    private func handleDigitInput(index: Int, newValue: String) {
        let oldValue = viewModel.verifyCodeData.code[index]
        
        // Filter to only numbers
        let filteredValue = newValue.filter { $0.isNumber }
        
        if filteredValue.count > 1 {
            // This is likely a paste operation
            handlePasteOperation(filteredValue)
            return
        }
        
        if filteredValue.count == 1 {
            // Single digit entry - auto advance
            viewModel.updateCode(at: index, with: filteredValue)
            
            // Auto-advance to next field
            if index < codeLength - 1 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    focusedField = index + 1
                }
            } else {
                // Last digit entered
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    focusedField = nil
                }
            }
        }
    }
    private func handleBackspace(index: Int) {
        if !viewModel.verifyCodeData.code[index].isEmpty {
            // Current box has a value? Just clear it.
            viewModel.updateCode(at: index, with: "")
        } else if index > 0 {
            // Current box is empty? Move back and clear the previous one.
            focusedField = index - 1
            viewModel.updateCode(at: index - 1, with: "")
        }
    }
    private func handlePasteOperation(_ pastedText: String) {
        let digits = Array(pastedText.filter { $0.isNumber }.prefix(codeLength))
        
        // Fill all fields with pasted digits
        for (index, digit) in digits.enumerated() {
            viewModel.updateCode(at: index, with: String(digit))
        }
        
        // Clear focus after paste
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            focusedField = nil
        }
    }
    
    private func handleAutoFill(_ newValue: String) {
        // Handle SMS auto-fill
        guard newValue.count == codeLength else { return }
        
        let digits = Array(newValue.filter { $0.isNumber })
        guard digits.count == codeLength else { return }
        
        // Fill all fields
        for (index, digit) in digits.enumerated() {
            viewModel.updateCode(at: index, with: String(digit))
        }
        
        // Clear the auto-fill field for next use
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            autoFillCode = ""
        }
        
        // Auto-verify
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            verifyCode()
        }
    }
    
    private func handleOTPInput(_ newValue: String) {
        guard newValue.count == codeLength else { return }
        
        let digits = Array(newValue.filter { $0.isNumber })
        guard digits.count == codeLength else { return }
        
        // Fill all fields
        for (index, digit) in digits.enumerated() {
            viewModel.updateCode(at: index, with: String(digit))
        }
        
        // Clear the OTP text
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            otpText = ""
        }
    }
    
    private func checkAndAutoVerify() {
        // Check if all fields are filled
        let isComplete = viewModel.verifyCodeData.code.allSatisfy { !$0.isEmpty }
        
        if isComplete {
            // All fields filled, auto-verify after short delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                if viewModel.verifyCodeData.isCodeValid {
                    verifyCode()
                }
            }
        }
    }
    
    private func prepareForOTPAutoFill() {
        // Clear any previous data
        autoFillCode = ""
        otpText = ""
        
        // iOS will automatically show OTP suggestions from SMS
        // with textContentType(.oneTimeCode)
    }
    
    private func verifyCode() {
        focusedField = nil
        if viewModel.isFrom == "0" {
            viewModel.verifyCodeByRegister()
        } else {
            viewModel.verifyCode()
        }
    }
    
    private func handleVerificationSuccess() {
        UserDefaults.standard.setValue("0", forKeyPath: "IS_FIRST_PROFILE_VIEW")
        UserDefaults.standard.synchronize()
        appRootManager.currentState = .profile
    }
    
    private func handleAutoNavigation() {
        if let isNewUser = viewModel.userData?.isNewUser, isNewUser {
            guard !viewModel.navigateToOwnerPropertyList else { return }
            viewModel.navigateToOwnerPropertyList = true
        } else {
            guard !viewModel.navigateToOwnerPropertyList else { return }
            viewModel.navigateToOwnerPropertyList = true
        }
    }
    
    // MARK: - Resend Section
    private var resendSection: some View {
        HStack {
            Text("Didn't receive a code?")
                .font(.body)
                .foregroundColor(.secondary)
            
            if viewModel.isResending {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle())
                    .scaleEffect(0.8)
            } else if viewModel.verifyCodeData.canResend {
                Button("Resend") {
                    if viewModel.isFrom == "0" {
                        viewModel.resendCodeByRegister()
                    } else {
                        viewModel.resendCode()
                    }
                }
                .font(.body)
                .fontWeight(.semibold)
                .foregroundColor(Color(red: 40/255, green: 54/255, blue: 125/255))
            } else {
                Text("Resend (\(viewModel.verifyCodeData.formattedTimer))")
                    .font(.body)
                    .foregroundColor(.gray)
            }
        }
        .padding(.top, 8)
    }
    
    // MARK: - Verify Button
    private var verifyButton: some View {
        Button(action: {
            focusedField = nil
            print("Phone Number: ",viewModel.phoneNumber,"Phone Number: ",viewModel.phone)
            verifyCode()
        }) {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Verify")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                Color.init(hex: "579752")
            )
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        //.disabled(!viewModel.verifyCodeData.isCodeValid || viewModel.isLoading)
        .padding(.top, 30)
    }
}

// MARK: - Code Digit View (Visual Only)
struct CodeDigitView: View {
    let digit: String
    let isFocused: Bool
    let index: Int
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .stroke(isFocused ? Color.blue : Color.gray.opacity(0.5), lineWidth: 2)
                .frame(width: 50, height: 60)
                .background(Color(.systemBackground))
            
            if digit.isEmpty {
                Text(isFocused ? "|" : "•")
                    .font(.title)
                    .fontWeight(.semibold)
                    .foregroundColor(isFocused ? .blue : .gray.opacity(0.5))
                    .animation(.easeInOut(duration: 0.3), value: isFocused)
            } else {
                Text(digit)
                    .font(.title)
                    .fontWeight(.semibold)
                    .foregroundColor(.primary)
            }
        }
    }
}



// MARK: - Preview
struct VerifyCodeView_Previews: PreviewProvider {
    static var previews: some View {
        VerifyCodeView(phoneNumber: "User53684@gmail.com", isFrom: "1")
    }
}
