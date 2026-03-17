//
//  P2_UploadReportsView.swift
//  OPHC
//
//  Created by ADMIN on 04/03/26.
//

// P2_UploadReportsView.swift
import SwiftUI
internal import UniformTypeIdentifiers

struct P2_UploadReportsView: View {
    @ObservedObject var viewModel: ProfileViewModel
    @State private var showingImagePicker = false
    @State private var showingDocumentPicker = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Header with time and back button
            HStack {
//                Text("9:41")
//                    .font(.system(size: 16, weight: .semibold))
                
                //Spacer()
                
                Button(action: {
                    viewModel.currentPage = 1
                }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Back")
                    }
                    .foregroundColor(.blue)
                }
                
                Spacer()
                Spacer()
                Spacer()
            }
            .padding(.leading)
            .padding(.top, 8)
            
            ScrollView {
                VStack(spacing: 24) {
                    // Title
                    Text("Upload Medical Reports")
                        .font(.system(size: 24, weight: .bold))
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 20)
                    
                    // Subtitle
                    Text("Upload your medical documents or records for the doctor to review")
                        .font(.system(size: 16))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.bottom, 8)
                    Image("upload")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 100, height: 200)
                    
                    // Upload Card
                    VStack(spacing: 16) {
                        // Tap to upload area
                        Button(action: {
                            showingDocumentPicker = true
                        }) {
                            VStack(spacing: 12) {
                                Image(systemName: "icloud.and.arrow.up")
                                    .font(.system(size: 40))
                                    .foregroundColor(Color.init(hex: "579752"))
                                
                                Text("Tap to upload reports")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundColor(Color.init(hex: "579752"))
                                
                                Text("PDF, JPG, PNG")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                            }
                            .frame(width: 380, height: 80)
                            .padding(.vertical, 40)
                            .background(Color.init(hex: "579752").opacity(0.1))
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.init(hex: "579752"), style: StrokeStyle(lineWidth: 1, dash: [5]))
                            )
                        }
                        
                        // Quick upload options
                        HStack(spacing: 12) {
                            Button(action: { showingImagePicker = true }) {
                                HStack {
                                    Image(systemName: "photo.fill")
                                    Text("Image")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(.systemGray6))
                                .foregroundColor(Color.init(hex: "579752"))
                                .cornerRadius(8)
                            }
                            
                            Button(action: { showingDocumentPicker = true }) {
                                HStack {
                                    Image(systemName: "doc.fill")
                                    Text("Document")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color(.systemGray6))
                                .foregroundColor(Color.init(hex: "579752"))
                                .cornerRadius(8)
                            }
                        }
                    }
                    
                    // Recent uploads section
                    if !viewModel.medicalReports.isEmpty {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Recent uploads")
                                .font(.system(size: 18, weight: .semibold))
                            
                            ForEach(Array(viewModel.medicalReports.enumerated()), id: \.element.id) { index, report in
                                HStack {
                                    // File icon
                                    Image(systemName: report.fileType.lowercased() == "pdf" ? "doc.fill" : "photo.fill")
                                        .font(.system(size: 24))
                                        .foregroundColor(report.fileType.lowercased() == "pdf" ? .red : .green)
                                        .frame(width: 32)
                                    
                                    // File info
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(report.fileName)
                                            .font(.system(size: 16, weight: .medium))
                                            .lineLimit(1)
                                        
                                        Text(report.formattedFileSize)
                                            .font(.system(size: 14))
                                            .foregroundColor(.gray)
                                    }
                                    
                                    Spacer()
                                    
                                    // Delete button
                                    Button(action: {
                                        viewModel.removeMedicalReport(at: index)
                                    }) {
                                        Image(systemName: "xmark.circle.fill")
                                            .foregroundColor(.red)
                                            .font(.system(size: 20))
                                    }
                                }
                                .padding()
                                .background(Color(.systemGray6))
                                .cornerRadius(8)
                            }
                        }
                    }
                    
                    // Submit Button
                    Button(action: {
                        viewModel.uploadReports()
                    }) {
                        HStack {
                            if viewModel.isUploading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                    .padding(.trailing, 8)
                            }
                            
                            Text(viewModel.isUploading ? "Uploading..." : "Submit")
                                .font(.system(size: 18, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        //.background(viewModel.medicalReports.isEmpty ? Color.gray.opacity(0.5) : Color.blue)
                        .background(
                            Color.init(hex: "579752")
                        )
                        .cornerRadius(10)
                    }
                    .disabled(viewModel.medicalReports.isEmpty || viewModel.isUploading)
                    
                    // Upload progress
                    if viewModel.isUploading {
                        VStack(spacing: 8) {
                            ProgressView(value: viewModel.uploadProgress, total: 1.0)
                                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                            
                            Text("\(Int(viewModel.uploadProgress * 100))%")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 16)
                    }
                }
                .padding(.horizontal, 24)
            }
        }
        .background(Color.white)
        .sheet(isPresented: $showingImagePicker) {
            ImagePicker { image in
                if let imageData = image.jpegData(compressionQuality: 0.7) {
                    let report = MedicalReport(
                        fileName: "Image_\(Date().timeIntervalSince1970).jpg",
                        fileSize: Double(imageData.count) / (1024 * 1024),
                        fileData: imageData,
                        fileType: "jpg"
                    )
                    viewModel.addMedicalReport(report)
                }
            }
        }
        .sheet(isPresented: $showingDocumentPicker) {
            DocumentPicker { urls in
                for url in urls {
                    guard url.startAccessingSecurityScopedResource() else { continue }
                    defer { url.stopAccessingSecurityScopedResource() }
                    
                    do {
                        let data = try Data(contentsOf: url)
                        let report = MedicalReport(
                            fileName: url.lastPathComponent,
                            fileSize: Double(data.count) / (1024 * 1024),
                            fileData: data,
                            fileType: url.pathExtension
                        )
                        viewModel.addMedicalReport(report)
                    } catch {
                        print("Error loading document: \(error)")
                    }
                }
            }
        }
    }
}

// MARK: - Updated Preview
struct P2_UploadReportsView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = ProfileViewModel()
        // Pre-fill with sample data
        
        
        return P2_UploadReportsView(viewModel: viewModel)
    }
}
