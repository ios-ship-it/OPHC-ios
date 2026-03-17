// P1_ProfileView.swift
import SwiftUI
//internal import UniformTypeIdentifiers

struct P1_ProfileView: View {
    @EnvironmentObject private var appRootManager: AppRootManager
    @ObservedObject var viewModel: ProfileViewModel
    @State private var selectedSex = "Male"
    @State private var profileImage: UIImage?
    @State private var showingImagePicker = false
    let sexOptions = ["Male", "Female", "Other"]
    
    @State private var aadhaarImage: UIImage?  // Add this with other @State variables
    @State private var showingAadhaarPicker = false  // Add this
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HeaderView()
            
            
            ScrollView {
                VStack(spacing: 24) {
                    // Title
                    TitleView(text: "Create Profile")
                        .padding(.top, 20)
                    
                    // Profile Image with Plus Button
                    ProfileImageView(
                        profileImage: $profileImage,
                        onTap: { showingImagePicker = true }
                    )
                    
                    // Form Fields
                    FormFieldsView(
                        fullName: $viewModel.fullName,
                        selectedSex: $selectedSex,
                        sexOptions: sexOptions,
                        //dateOfBirth: $viewModel.profile.dateOfBirth,
                        phoneNumber: $viewModel.phoneNumber,
                        aadhaarNumber: $viewModel.aadhaarNumber,
                        aadhaarImage: $aadhaarImage,  // Add this
                        onAadhaarUploadTap: { showingAadhaarPicker = true }  // Add this
                    )
                    
                    // Continue Button
                    ContinueButtonView(
                        isEnabled: viewModel.canSubmitProfile,
                        action: viewModel.submitProfile
                    )
                    
                    // Terms and Privacy
                    TermsPrivacyView(viewModel: viewModel)
                        .padding(.top, 20)
                }
                .padding(.horizontal, 24)
            }
        }
        .onTapGesture {
                            UIApplication.shared.endEditing()
                        }
        .background(Color.white)
        .onChange(of: selectedSex) { newValue in
            viewModel.sex = newValue
        }
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker { image in
                profileImage = image
                // Optionally store image data in viewModel if needed
                // viewModel.profile.profileImageData = image.jpegData(compressionQuality: 0.7)
            }
        }
        .sheet(isPresented: $showingAadhaarPicker) {  // Add this new sheet
            ImagePicker { image in
                aadhaarImage = image
            }
        }
    }
}

// MARK: - Profile Image View
struct ProfileImageView: View {
    @Binding var profileImage: UIImage?
    let onTap: () -> Void
    
    var body: some View {
        VStack {
            ZStack(alignment: .bottomTrailing) {
                // Profile Image
                if let image = profileImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 120, height: 120)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(Color.blue, lineWidth: 2)
                        )
                } else {
                    // Default placeholder
                    Circle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 120, height: 120)
                        .overlay(
                            Image(systemName: "person.fill")
                                .font(.system(size: 50))
                                .foregroundColor(.gray)
                        )
                        .overlay(
                            Circle()
                                .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                        )
                }
                
                // Plus Button
                Button(action: onTap) {
                    ZStack {
                        Circle()
                            .fill(Color.init(hex: "579752"))
                            .frame(width: 36, height: 36)
                        
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                .offset(x: -4, y: -4)
            }
            
            Text("Add Profile Photo")
                .font(.system(size: 14))
                .foregroundColor(.blue)
                .padding(.top, 4)
        }
        .padding(.bottom, 8)
    }
}

// Alternative Design: Circular with camera icon overlay
struct ProfileImageViewAlt: View {
    @Binding var profileImage: UIImage?
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Profile Image
                if let image = profileImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 120, height: 120)
                        .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 120, height: 120)
                        .overlay(
                            Image(systemName: "camera.fill")
                                .font(.system(size: 30))
                                .foregroundColor(.gray)
                        )
                }
                
                // Camera Icon Overlay at Bottom
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Circle()
                            .fill(Color.blue)
                            .frame(width: 32, height: 32)
                            .overlay(
                                Image(systemName: "camera.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white)
                            )
                            .offset(x: 8, y: 8)
                    }
                }
                .frame(width: 120, height: 120)
            }
        }
        .padding(.bottom, 8)
    }
}

// MARK: - Rest of the existing views (HeaderView, TitleView, FormFieldsView, etc.)
// These remain the same as before

struct HeaderView: View {
    @EnvironmentObject private var appRootManager: AppRootManager
    var body: some View {
        HStack {
//            Text("9:41")
//                .font(.system(size: 16, weight: .semibold))
            Button(action: {
                appRootManager.currentState = .login
            }) {
                HStack {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
                .foregroundColor(.blue)
            }
            Spacer()
        }
        .padding(.horizontal)
        .padding(.top, 8)
    }
}

struct TitleView: View {
    let text: String
    
    var body: some View {
        Text(text)
            .font(.system(size: 28, weight: .bold))
            .frame(maxWidth: .infinity, alignment: .center)
    }
}

struct FormFieldsView: View {
    
    @State private var showingDocumentPicker = false
    @State private var aadhaarFileURL: URL?
    
    @Binding var fullName: String
    @Binding var selectedSex: String
    let sexOptions: [String]
    //@Binding var dateOfBirth: String
    @Binding var phoneNumber: String
    @Binding var aadhaarNumber: String
    
    @Binding var aadhaarImage: UIImage?  // Add this line
    let onAadhaarUploadTap: () -> Void    // Add this line
    
    var body: some View {
        VStack(spacing: 16) {
            // Full Name with icon
            IconTextField(
                icon: "person.fill",
                placeholder: "Full Name",
                text: $fullName
            )
            
            // Sex with icon and picker
            SexPickerView(
                selectedSex: $selectedSex,
                sexOptions: sexOptions
            )
            
            // Date of Birth with icon
            //DOBTextField(dateOfBirth: $dateOfBirth)
            //DatePickerField(dateOfBirth: $dateOfBirth)
            
            // Phone with +91
            PhoneTextField(phoneNumber: $phoneNumber)
            
            // Aadhaar with icon
            AadhaarTextField(aadhaarNumber: $aadhaarNumber)
            
            // Aadhaar Upload Button
            /*AadhaarUploadButtonView(onTap: {
                showingDocumentPicker = true
            })
            .sheet(isPresented: $showingDocumentPicker) {
                DocumentPicker { url in
                    aadhaarFileURL = url
                    // Optionally store file reference in viewModel
                    // viewModel.profile.aadhaarFileURL = url
                }
            }*/

            // Aadhaar Upload Button
            AadhaarUploadButton(
                aadhaarImage: $aadhaarImage,
                onTap: onAadhaarUploadTap
            )
            
        }
    }
}

struct AadhaarUploadButton: View {
    @Binding var aadhaarImage: UIImage?
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                // Icon
                ZStack {
                    Circle()
                        .fill(Color.init(hex: "579752").opacity(0.1))
                        .frame(width: 36, height: 36)
                    
                    Image(systemName: "plus")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(Color.init(hex: "579752"))
                }
                
                // Text
                VStack(alignment: .leading, spacing: 2) {
                    Text("Upload Aadhaar")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                    
                    if aadhaarImage != nil {
                        Label(
                            title: { Text("Uploaded") },
                            icon: { Image(systemName: "checkmark.circle.fill") }
                        )
                        .font(.system(size: 12))
                        .foregroundColor(Color.init(hex: "579752"))
                    } else {
                        Text("Upload front side of Aadhaar")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                }
                
                Spacer()
                
                // Optional chevron
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
        }
    }
}

struct AadhaarUploadButtonView: View {
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color.init(hex: "579752"))
                        .frame(width: 36, height: 36)
                    
                    Image(systemName: "plus")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                }
                
                Text("Upload Aadhaar")
                    .font(.system(size: 14))
                    .foregroundColor(.black)
            }
            .padding(.vertical, 8)
        }
    }
}


struct DatePickerField: View {
    @Binding var dateOfBirth: String
    @State private var selectedDate = Date()
    @State private var showDatePicker = false
    
    var body: some View {
        VStack {
            Button(action: { showDatePicker.toggle() }) {
                HStack {
                    Image(systemName: "calendar")
                        .foregroundColor(.gray)
                        .frame(width: 24)
                    
                    Text(dateOfBirth.isEmpty ? "Date of Birth" : dateOfBirth)
                        .foregroundColor(dateOfBirth.isEmpty ? .gray : .primary)
                    
                    Spacer()
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
            }
        }
        .sheet(isPresented: $showDatePicker) {
            DatePickerSheet(selectedDate: $selectedDate, dateString: $dateOfBirth)
        }
    }
}

struct DatePickerSheet: View {
    @Binding var selectedDate: Date
    @Binding var dateString: String
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                DatePicker("Select Date", selection: $selectedDate, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .padding()
            }
            .navigationTitle("Select Date of Birth")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        let formatter = DateFormatter()
                        formatter.dateStyle = .medium
                        dateString = formatter.string(from: selectedDate)
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct SexPickerView: View {
    @Binding var selectedSex: String
    let sexOptions: [String]
    
    var body: some View {
        HStack(spacing: 12) {
            Image("sex")
                .foregroundColor(.gray)
                .frame(width: 24)
            
            Picker("Sex", selection: $selectedSex) {
                ForEach(sexOptions, id: \.self) { sex in
                    Text(sex).tag(sex)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

struct ContinueButtonView: View {
    let isEnabled: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text("Continue")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                //.background(isEnabled ? Color.blue : Color.gray.opacity(0.5))
                .background(
                    Color.init(hex: "579752")
                )
                .cornerRadius(10)
        }
        .disabled(!isEnabled)
    }
}


struct TermsPrivacyView: View {
    @EnvironmentObject private var appRootManager: AppRootManager
    @ObservedObject var viewModel: ProfileViewModel
    
    var body: some View {
        HStack(spacing: 0){
            Button(action: {
                print("viewModel.agreedToTerms: \(viewModel.agreedToTerms)")
                viewModel.agreedToTerms.toggle()
                print("viewModel.agreedToTerms: \(viewModel.agreedToTerms)")
            }) {
                
                Image(systemName: viewModel.agreedToTerms ? "checkmark.square.fill" : "square")
                    .foregroundColor(viewModel.agreedToTerms ? .blue : .gray)
                    .font(.system(size: 20))
                    .padding(.horizontal,5)
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.trailing)
            VStack(spacing: 4) {
                Text("By continuing, you agree to our")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                HStack(spacing: 4) {
                    /*Text("Terms")
                     .font(.system(size: 14))
                     .foregroundColor(.blue)*/
                    Button("Terms") {
                        //viewModel.showTermsPage = true
                        UserDefaults.standard.setValue("2", forKeyPath: "FROM_REGISTER")
                        UserDefaults.standard.synchronize()
                        appRootManager.currentState = .terms
                    }
                    .font(.system(size: 16))
                    .foregroundColor(.blue)
                    .underline()
                    
                    Text("and")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                    
                    /*Text("Privacy Policy")
                     .font(.system(size: 14))
                     .foregroundColor(.blue)*/
                    Button("Privacy Policies") {
                        //viewModel.showPrivacyPage = true
                        appRootManager.currentState = .privacy
                    }
                    .font(.system(size: 16))
                    .foregroundColor(.blue)
                    .underline()
                }
            }
        }
    }
}

extension UIApplication {
    func endEditing() {
        sendAction(#selector(UIResponder.resignFirstResponder),
                   to: nil, from: nil, for: nil)
    }
}

// MARK: - Updated Preview
struct P1_ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = ProfileViewModel()
        // Pre-fill with sample data
        viewModel.fullName = "John Doe"
        viewModel.sex = "Male"
        viewModel.dateOfBirth = "15/03/90"
        viewModel.phoneNumber = "9876543210"
        viewModel.aadhaarNumber = "123456789012"
        
        return P1_ProfileView(viewModel: viewModel)
    }
}
