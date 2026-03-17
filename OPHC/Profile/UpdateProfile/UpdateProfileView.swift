//
//  P1_ProfileView.swift
//  OPHC
//
//  Created by ADMIN on 12/03/26.
//

// UpdateProfileView.swift
import SwiftUI
internal import UniformTypeIdentifiers

struct UpdateProfileView: View {
    @EnvironmentObject private var appRootManager: AppRootManager
    @ObservedObject var viewModel: ProfileCreationViewModel
    @State private var editedProfile: UserProfileModel
    @State private var selectedSex: String
    @State private var profileImage: UIImage?
    @State private var showingImagePicker = false
    @State private var showingDocumentPicker = false
    @State private var isEditing = false
    @State private var showingDeleteConfirmation = false
    @State private var expandedSections: Set<String> = ["profile", "reports"]
    
    let sexOptions = ["Male", "Female", "Other"]
    
    init(viewModel: ProfileCreationViewModel) {
        self.viewModel = viewModel
        _editedProfile = State(initialValue: viewModel.userProfile)
        _selectedSex = State(initialValue: viewModel.userProfile.sex)
        _profileImage = State(initialValue: viewModel.userProfile.profileImage)
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Custom Navigation Bar
            UpdateProfileNavBar(
                title: "My Profile",
                onBack: {
                    //viewModel.goBack()
                    appRootManager.currentState = .login
                },
                onEdit: { isEditing.toggle() },
                isEditing: isEditing
            )
            
            ScrollView {
                VStack(spacing: 24) {
                    // Profile Image Section
                    UpdateProfileImageView(
                        profileImage: $profileImage,
                        isEditing: isEditing,
                        onTap: { showingImagePicker = true }
                    )
                    
                    // Personal Information Section (P1)
                    personalInfoSection
                    
                    // Medical Reports Section (P2)
                    medicalReportsSection
                    
                    // Action Buttons
                    if isEditing {
                        EditActionButtonsView(
                            onSave: saveChanges,
                            onCancel: cancelEditing
                        )
                    }
                    
                    // Danger Zone
                    if isEditing {
                        DangerZoneView(
                            onDelete: { showingDeleteConfirmation = true }
                        )
                    }
                }
                .padding()
            }
        }
        .background(Color(.systemGray6))
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker { image in
                profileImage = image
                editedProfile.profileImage = image
            }
        }
        .sheet(isPresented: $showingDocumentPicker) {
            DocumentPicker { urls in
                if let url = urls.first {
                    handleDocumentPicker(url: url)
                }
            }
        }
        .alert("Delete Profile", isPresented: $showingDeleteConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                deleteProfile()
            }
        } message: {
            Text("Are you sure you want to delete your profile? This action cannot be undone.")
        }
        .alert("Success", isPresented: $viewModel.showSuccess) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.successMessage)
        }
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage)
        }
    }
    
    // MARK: - Personal Information Section (P1)
    private var personalInfoSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Section Header with Collapse/Expand
            Button(action: {
                if expandedSections.contains("profile") {
                    expandedSections.remove("profile")
                } else {
                    expandedSections.insert("profile")
                }
            }) {
                HStack {
                    Text("Personal Information")
                        .font(.system(size: 18, weight: .semibold))
                    
                    Spacer()
                    
                    Image(systemName: expandedSections.contains("profile") ? "chevron.up" : "chevron.down")
                        .foregroundColor(.blue)
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            if expandedSections.contains("profile") {
                if isEditing {
                    // Editable Form
                    EditProfileFormView(
                        editedProfile: $editedProfile,
                        selectedSex: $selectedSex,
                        sexOptions: sexOptions
                    )
                } else {
                    // View Only Profile Info
                    ProfileInfoView(profile: editedProfile)
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Medical Reports Section (P2)
    private var medicalReportsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Section Header with Collapse/Expand
            Button(action: {
                if expandedSections.contains("reports") {
                    expandedSections.remove("reports")
                } else {
                    expandedSections.insert("reports")
                }
            }) {
                HStack {
                    Text("Medical Reports")
                        .font(.system(size: 18, weight: .semibold))
                    
                    Spacer()
                    
                    Image(systemName: expandedSections.contains("reports") ? "chevron.up" : "chevron.down")
                        .foregroundColor(.blue)
                }
            }
            .buttonStyle(PlainButtonStyle())
            
            if expandedSections.contains("reports") {
                VStack(spacing: 16) {
                    // Upload Card (only visible in edit mode)
                    if isEditing {
                        UploadCardView(
                            onTap: { showingDocumentPicker = true },
                            onImageTap: { showingImagePicker = true },
                            onDocumentTap: { showingDocumentPicker = true }
                        )
                    }
                    
                    // Reports List
                    if !editedProfile.medicalReports.isEmpty {
                        MedicalReportsListView(
                            reports: editedProfile.medicalReports,
                            isEditing: isEditing,
                            onDelete: { index in
                                deleteReport(at: index)
                            }
                        )
                    } else if !isEditing {
                        // Empty state
                        VStack(spacing: 12) {
                            Image(systemName: "doc.text.magnifyingglass")
                                .font(.system(size: 40))
                                .foregroundColor(.gray)
                            
                            Text("No medical reports uploaded")
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 40)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 5, x: 0, y: 2)
    }
    
    // MARK: - Helper Methods
    private func handleDocumentPicker(url: URL) {
        guard url.startAccessingSecurityScopedResource() else { return }
        defer { url.stopAccessingSecurityScopedResource() }
        
        do {
            let data = try Data(contentsOf: url)
            let report = UserMedicalReport(
                fileName: url.lastPathComponent,
                fileSize: Double(data.count) / (1024 * 1024),
                fileData: data,
                fileType: url.pathExtension
            )
            editedProfile.medicalReports.append(report)
        } catch {
            print("Error loading document: \(error)")
        }
    }
    
    private func saveChanges() {
        editedProfile.sex = selectedSex
        editedProfile.profileImage = profileImage
        viewModel.updateProfile(updatedProfile: editedProfile)
        isEditing = false
    }
    
    private func cancelEditing() {
        editedProfile = viewModel.userProfile
        selectedSex = viewModel.userProfile.sex
        profileImage = viewModel.userProfile.profileImage
        isEditing = false
    }
    
    private func deleteReport(at index: Int) {
        editedProfile.medicalReports.remove(at: index)
    }
    
    private func deleteProfile() {
        UserDefaults.standard.removeObject(forKey: "savedUserProfile")
        viewModel.goToHome()
    }
}

// MARK: - Navigation Bar
struct UpdateProfileNavBar: View {
    let title: String
    let onBack: () -> Void
    let onEdit: () -> Void
    let isEditing: Bool
    
    var body: some View {
        HStack {
            // Back Button
            Button(action: onBack) {
                HStack(spacing: 4) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                    Text("Back")
                        .font(.system(size: 16))
                }
                .foregroundColor(.blue)
            }
            
            Spacer()
            
            // Title
            Text(title)
                .font(.system(size: 18, weight: .semibold))
            
            Spacer()
            
            // Edit/Done Button
            Button(action: onEdit) {
                Text(isEditing ? "Done" : "Edit")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.blue)
            }
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(Color.white)
        .shadow(color: Color.black.opacity(0.05), radius: 2, y: 2)
    }
}

// MARK: - Profile Image View
struct UpdateProfileImageView: View {
    @Binding var profileImage: UIImage?
    let isEditing: Bool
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
                
                // Edit Button (only visible in edit mode)
                if isEditing {
                    Button(action: onTap) {
                        ZStack {
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 36, height: 36)
                            
                            Image(systemName: "camera.fill")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    .offset(x: -4, y: -4)
                }
            }
            
            if isEditing {
                Text("Tap to change photo")
                    .font(.system(size: 14))
                    .foregroundColor(.blue)
                    .padding(.top, 4)
            }
        }
        .padding(.bottom, 8)
    }
}

// MARK: - Profile Info View (Read-only)
struct ProfileInfoView: View {
    let profile: UserProfileModel
    
    var body: some View {
        VStack(spacing: 16) {
            InfoCard(
                icon: "person.fill",
                title: "Full Name",
                value: profile.fullName
            )
            
            InfoCard(
                icon: "person.2.fill",
                title: "Sex",
                value: profile.sex
            )
            
            InfoCard(
                icon: "calendar",
                title: "Date of Birth",
                value: profile.formattedDateOfBirth
            )
            
            InfoCard(
                icon: "phone.fill",
                title: "Mobile Number",
                value: profile.formattedPhoneNumber
            )
            
            InfoCard(
                icon: "creditcard.fill",
                title: "Aadhaar Number",
                value: profile.formattedAadhaarNumber
            )
        }
    }
}

struct InfoCard: View {
    let icon: String
    let title: String
    let value: String
    
    var body: some View {
        HStack(spacing: 16) {
            // Icon
            Circle()
                .fill(Color.blue.opacity(0.1))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: icon)
                        .foregroundColor(.blue)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
                
                Text(value)
                    .font(.system(size: 16, weight: .medium))
            }
            
            Spacer()
            
            Image(systemName: "checkmark.seal.fill")
                .foregroundColor(.green)
                .opacity(0.7)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Edit Profile Form
struct EditProfileFormView: View {
    @Binding var editedProfile: UserProfileModel
    @Binding var selectedSex: String
    let sexOptions: [String]
    
    var body: some View {
        VStack(spacing: 16) {
            // Full Name
            VStack(alignment: .leading, spacing: 4) {
                Text("Full Name")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
                
                IconTextField(
                    icon: "person.fill",
                    placeholder: "Enter full name",
                    text: $editedProfile.fullName
                )
            }
            
            // Sex Picker
            VStack(alignment: .leading, spacing: 4) {
                Text("Sex")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
                
                SexPickerView(
                    selectedSex: $selectedSex,
                    sexOptions: sexOptions
                )
            }
            
            // Date of Birth
            VStack(alignment: .leading, spacing: 4) {
                Text("Date of Birth")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
                
                DOBTextField(dateOfBirth: $editedProfile.dateOfBirth)
            }
            
            // Phone Number
            VStack(alignment: .leading, spacing: 4) {
                Text("Mobile Number")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
                
                PhoneTextField(phoneNumber: $editedProfile.phoneNumber)
            }
            
            // Aadhaar Number
            VStack(alignment: .leading, spacing: 4) {
                Text("Aadhaar Number")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
                
                AadhaarTextField(aadhaarNumber: $editedProfile.aadhaarNumber)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Sex Picker
/*struct SexPickerView: View {
    @Binding var selectedSex: String
    let sexOptions: [String]
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "person.2.fill")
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
        .background(Color.white)
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
}*/

// MARK: - Upload Card
struct UploadCardView: View {
    let onTap: () -> Void
    let onImageTap: () -> Void
    let onDocumentTap: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            // Tap to upload area
            Button(action: onTap) {
                VStack(spacing: 12) {
                    Image(systemName: "icloud.and.arrow.up")
                        .font(.system(size: 40))
                        .foregroundColor(.blue)
                    
                    Text("Tap to upload reports")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.blue)
                    
                    Text("PDF, JPG, PNG")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.blue, style: StrokeStyle(lineWidth: 1, dash: [5]))
                )
            }
            
            // Quick upload options
            HStack(spacing: 12) {
                Button(action: onImageTap) {
                    HStack {
                        Image(systemName: "photo.fill")
                        Text("Image")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
                
                Button(action: onDocumentTap) {
                    HStack {
                        Image(systemName: "doc.fill")
                        Text("Document")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
            }
        }
    }
}

// MARK: - Medical Reports List
struct MedicalReportsListView: View {
    let reports: [UserMedicalReport]
    let isEditing: Bool
    let onDelete: (Int) -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(Array(reports.enumerated()), id: \.element.id) { index, report in
                HStack {
                    // File Icon
                    Image(systemName: report.fileIcon)
                        .font(.system(size: 20))
                        .foregroundColor(report.fileColor)
                        .frame(width: 32)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(report.fileName)
                            .font(.system(size: 15, weight: .medium))
                            .lineLimit(1)
                        
                        HStack {
                            Text(report.formattedFileSize)
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                            
                            Text("•")
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                            
                            Text(report.uploadDate, style: .date)
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }
                    }
                    
                    Spacer()
                    
                    if isEditing {
                        Button(action: { onDelete(index) }) {
                            Image(systemName: "trash.fill")
                                .foregroundColor(.red)
                                .font(.system(size: 16))
                        }
                    } else {
                        Image(systemName: "doc.viewfinder")
                            .foregroundColor(.blue)
                            .font(.system(size: 16))
                    }
                }
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(8)
            }
        }
    }
}

// MARK: - Edit Action Buttons
struct EditActionButtonsView: View {
    let onSave: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Button(action: onCancel) {
                Text("Cancel")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(10)
            }
            
            Button(action: onSave) {
                Text("Save Changes")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
            }
        }
    }
}

// MARK: - Danger Zone
struct DangerZoneView: View {
    let onDelete: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Danger Zone")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.red)
            
            Button(action: onDelete) {
                HStack {
                    Image(systemName: "trash.fill")
                    Text("Delete Profile")
                        .font(.system(size: 16, weight: .medium))
                    Spacer()
                    Image(systemName: "chevron.right")
                }
                .foregroundColor(.red)
                .padding()
                .background(Color.white)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.red.opacity(0.3), lineWidth: 1)
                )
            }
        }
    }
}

// MARK: - Preview
struct UpdateProfileView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = ProfileCreationViewModel()
        
        // Sample data
        viewModel.userProfile.fullName = "John Doe"
        viewModel.userProfile.sex = "Male"
        viewModel.userProfile.dateOfBirth = "15/03/1990"
        viewModel.userProfile.phoneNumber = "9876543210"
        viewModel.userProfile.aadhaarNumber = "123456789012"
        
        let report1 = UserMedicalReport(
            fileName: "Blood Test Report.pdf",
            fileSize: 1.2,
            fileData: nil,
            fileType: "pdf"
        )
        
        let report2 = UserMedicalReport(
            fileName: "X-Ray Image.jpg",
            fileSize: 2.5,
            fileData: nil,
            fileType: "jpg"
        )
        
        viewModel.userProfile.medicalReports = [report1, report2]
        
        return UpdateProfileView(viewModel: viewModel)
    }
}
