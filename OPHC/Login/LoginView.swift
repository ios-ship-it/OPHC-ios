//
//  LoginView.swift
//  OPHC
//
//  Created by ADMIN on 26/02/26.
//

// Views/LoginView.swift
import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var appRootManager: AppRootManager
    @StateObject private var viewModel = LoginViewModel()
    @State private var isPasswordVisible = false
    @State private var isNavigateToSignUp = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 45) {
                        // Medical Logo Section
                        VStack(spacing: 15) {
                            
                            
                            Text("Sign In")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.black)
                                .padding(.top,45)
                            
                            FormView()
                            GoRegisterView()
                        }
                        
                    }
                }
            }
            //            .navigationDestination(isPresented: $isNavigateToSignUp) {
            //
            //                RegisterView()
            //            }
            
        }
    }
    
    struct FormView: View{
        
        @EnvironmentObject private var appRootManager: AppRootManager
        @StateObject private var viewModel = LoginViewModel()
        @State private var isPasswordVisible = false
        @State private var isNavigateToSignUp = false
        
        var body: some View {
            VStack{
                
                // Login Form
                VStack(spacing: 20) {
                    // Error Message
                    if let errorMessage = viewModel.errorMessage {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.white)
                            Text(errorMessage)
                                .font(.subheadline)
                                .foregroundColor(.black)
                            Spacer()
                        }
                        .padding()
                        .background(Color.red.opacity(0.3))
                        .cornerRadius(12)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color.red.opacity(0.5), lineWidth: 1)
                        )
                        .padding(.horizontal)
                    }
                    
                    // Phone Number Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email/Phone Number")
                            .font(.headline)
                            .foregroundColor(.black)
                        
                        HStack {
                            
                            
                            // Phone Number Input
                            TextField("", text: $viewModel.phoneNumber)
                                .placeholder(when: viewModel.phoneNumber.isEmpty) {
                                    Text("1234567890")
                                        .foregroundColor(.gray.opacity(0.9))
                                }
                                .foregroundColor(.black)
                                .keyboardType(.phonePad)
                                .textContentType(.telephoneNumber)
                                .padding(.horizontal, 15)
                                .padding(.vertical, 15)
                                .background(Color.gray.opacity(0.1))
                                .cornerRadius(12)
                                .onChange(of: viewModel.phoneNumber) { _ in
                                    viewModel.validatePhoneNumber()
                                }
                        }
                        
                        if let error = viewModel.validationErrors.phoneNumber {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                                .padding(.leading, 5)
                        }
                    }
                    .padding(.horizontal)
                    
                    
                    
                    // Login Button
                    Button(action: {
                        viewModel.login()
                    }) {
                        HStack {
                            if viewModel.isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Get OTP")
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 55)
                        .background(
                            Color.init(hex: "579752")
                        )
                        .foregroundColor(.white)
                        .cornerRadius(15)
                        .overlay(
                            RoundedRectangle(cornerRadius: 15)
                                .stroke(Color.white.opacity(0.5), lineWidth: 1)
                        )
                    }
                    .disabled(!viewModel.isFormValid || viewModel.isLoading)
                    //.opacity((!viewModel.isFormValid || viewModel.isLoading) ? 0.6 : 1)
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    
                }
                .padding(.vertical, 30)
                .background(
                    RoundedRectangle(cornerRadius: 25)
                        .fill(Color.white.opacity(0.1))
                        .background(
                            RoundedRectangle(cornerRadius: 25)
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )
                )
                .padding(.horizontal)
                
                
            }
            /*.navigationDestination(isPresented: $viewModel.navigateToOTP) {
                //VerifyCodeView(phoneNumber: viewModel.phoneNumber, isFrom: "1")
                //self.goTO_OTP_View()
            }*/
            .alert("OTP Sent", isPresented: $viewModel.navigateToOTP) {
                Button("OK", role: .cancel) {
                    // Navigate to OTP verification screen
                    //self.viewModel.navigateToOTP = true
                    
                    appRootManager.navigateToVerifyOtp(
                        phone: self.viewModel.phoneNumber,
                        otp: self.viewModel.tempToken ?? "",
                        isFrom: "1"
                    )
                }
            } message: {
                Text("An OTP has been sent to your phone number")
            }
        }
        
        
    }
    
    
    struct GoRegisterView: View{
        
        @EnvironmentObject private var appRootManager: AppRootManager
        
        
        var body: some View {
            VStack{
                // Sign Up Link
                HStack {
                    Text("Don't have an account?")
                        .foregroundColor(.black.opacity(0.8))
                    Button("Sign Up") {
                        // Handle sign up
                        appRootManager.currentState = .signup
                        //isNavigateToSignUp = true
                    }
                    .foregroundColor(.black)
                    .fontWeight(.semibold)
                }
                .font(.subheadline)
                .padding(.top, 10)
                
            }
            
        }
        
    }
}

// Views/HomeView.swift
/*import SwiftUI

struct HomeView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.4, green: 0.49, blue: 0.92),
                    Color(red: 0.46, green: 0.29, blue: 0.64)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Image(systemName: "checkmark.circle.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 100, height: 100)
                    .foregroundColor(.white)
                
                Text("Welcome!")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(.white)
                
                Text("You have successfully logged in")
                    .font(.title3)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
    }
}*/

// Custom Toggle Style for Checkbox
struct CheckboxToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            Image(systemName: configuration.isOn ? "checkmark.square.fill" : "square")
                .foregroundColor(configuration.isOn ? .white : .white.opacity(0.6))
                .font(.title3)
                .onTapGesture {
                    configuration.isOn.toggle()
                }
            configuration.label
        }
    }
}

// View extension for placeholder
extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content) -> some View {
        
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}


struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
    }
}
