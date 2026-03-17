//
//  HomeViewModel.swift
//  OPHC
//
//  Created by ADMIN on 16/03/26.
//

import Foundation
import SwiftUI
import Combine

// MARK: - HomeViewModel
class HomeScreenViewModel: ObservableObject {  // Renamed to HomeScreenViewModel
    @Published var doctors: [HomeDoctor] = []
    @Published var searchText: String = ""
    @Published var selectedTab: HomeTabItem = .home
    // Add this property to HomeScreenViewModel
    @Published var selectedFilter: FilterOption?
    
    @Published var bottomBarViewModel = BottomBarViewModel(items: [
            BottomBarItem(title: "Home", icon: "home", tag: 0),
            BottomBarItem(title: "Appointment", icon: "f5", tag: 1),
            BottomBarItem(title: "Consultation", icon: "comi", tag: 2),
            BottomBarItem(title: "Profile", icon: "profile", tag: 3)
        ])
    
    // Available doctors count
    var availableDoctorsCount: Int {
        filteredDoctors.count
    }
    
    // Filtered doctors based on search
    var filteredDoctors: [HomeDoctor] {
        if searchText.isEmpty {
            return doctors
        } else {
            return doctors.filter { doctor in
                doctor.name.localizedCaseInsensitiveContains(searchText) ||
                doctor.specialization.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    init() {
        loadMockDoctors()
    }
    
    func loadMockDoctors() {
        doctors = [
            HomeDoctor(
                name: "Dr. Surjith Korukonda",
                qualifications: "MBBS, MD",
                specialization: "General Physician",
                consultationFee: 500,
                rating: 4.8,
                ratingCount: 1200,
                imageName: nil
            ),
            HomeDoctor(
                name: "Dr. Rani Lakshmi",
                qualifications: "MBBS, DGO",
                specialization: "Gynecologist",
                consultationFee: 700,
                rating: 4.9,
                ratingCount: 1200,
                imageName: nil
            ),
            HomeDoctor(
                name: "Dr. Imran Syed",
                qualifications: "MBBS, MS",
                specialization: "Orthopaedic Surgeon",
                consultationFee: 400,
                rating: 4.7,
                ratingCount: 1200,
                imageName: nil
            ),
            HomeDoctor(
                name: "Dr. Surjith Korukonda",
                qualifications: "MBBS, MD",
                specialization: "General Physician",
                consultationFee: 500,
                rating: 4.8,
                ratingCount: 1200,
                imageName: nil
            ),
            HomeDoctor(
                name: "Dr. Rani Lakshmi",
                qualifications: "MBBS, DGO",
                specialization: "Gynecologist",
                consultationFee: 700,
                rating: 4.9,
                ratingCount: 1200,
                imageName: nil
            ),
            HomeDoctor(
                name: "Dr. Imran Syed",
                qualifications: "MBBS, MS",
                specialization: "Orthopaedic Surgeon",
                consultationFee: 400,
                rating: 4.7,
                ratingCount: 1200,
                imageName: nil
            )
        ]
    }
    
    func clearSearch() {
        searchText = ""
    }
    
    func selectFilter(_ filter: FilterOption) {
        if selectedFilter == filter {
            selectedFilter = nil // Toggle off if same filter
        } else {
            selectedFilter = filter
        }
    }

    
}

// MARK: - Doctor Card View
struct HomeDoctorCard: View {  // Renamed to HomeDoctorCard
    let doctor: HomeDoctor
    
    var body: some View {
        HStack{
            //Doctor Image
            Image("logo")
                .resizable()
                .scaledToFill()
                .clipShape(Circle())
                .overlay(Circle().stroke(style: StrokeStyle(lineWidth: 2, dash: [2])))
                .frame(width: 50, height: 50)
                .clipped()
                .padding(.bottom,68)
        VStack(alignment: .leading, spacing: 8) {
            // Doctor Name
            Text(doctor.name)
                .font(.headline)
                .fontWeight(.semibold)
            
            // Qualifications
            Text(doctor.qualifications)
                .font(.subheadline)
                .foregroundColor(.gray)
            
            // Specialization
            Text(doctor.specialization)
                .font(.subheadline)
                .foregroundColor(.gray)
            
            Divider()
            
            HStack {
                // Consultation Fee with rupee symbol
                VStack(spacing: 4) {
                    //Text("⭐️")
                        //.font(.caption)
                    Text("₹\(doctor.consultationFee) Consultation Fee")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                    HStack{
                        ForEach(0..<5) { _ in
                            Image(systemName: "star.fill")
                                .font(.caption)
                                .foregroundColor(.yellow)
                        }
                    }
                    Text("(\(doctor.formattedRatingCount))")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Book Button
                Button(action: {}) {
                    Text("Book")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(Color.init(hex: "579752"))
                        .frame(width: 60)
                        .padding(.vertical, 8)
                        .background(Color.init(hex: "579752").opacity(0.1))
                        .cornerRadius(6)
                }
                .padding(.top, 4)
                
            }
            
            
            
        }
        .padding()
        .background(Color.white)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(0.05), radius: 2, x: 0, y: 1)
        .padding(.horizontal, 2)
        
    }
    }
    
    
    
}


// Add this new view struct after HomeDoctorCard
struct FilterBarView: View {
    @ObservedObject var viewModel: HomeScreenViewModel
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(FilterOption.allCases, id: \.self) { filter in
                    Button(action: {
                        viewModel.selectFilter(filter)
                    }) {
                        VStack{
                            Image(filter.imageName)
                                .resizable()
                                .renderingMode(.template)
                                .frame(width: 25, height: 25)
                                .scaledToFill()
                                .padding(.bottom,5)
                                .foregroundColor(viewModel.selectedFilter == filter ? .white : Color.init(hex: "579752"))
                            Text(filter.rawValue)
                                .font(.subheadline)
                                .fontWeight(.medium)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(viewModel.selectedFilter == filter ? Color.init(hex: "579752") : Color.gray.opacity(0.1))
                        .foregroundColor(viewModel.selectedFilter == filter ? .white : Color.init(hex: "579752"))
                        .cornerRadius(20)
                    }
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
    }
}
