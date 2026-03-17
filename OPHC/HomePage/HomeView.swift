//
//  HomeView.swift
//  OPHC
//
//  Created by ADMIN on 16/03/26.
//
import Foundation
import SwiftUI


// MARK: - DoctorSearchHomeView (Renamed from HomeView to avoid conflict)
struct DoctorSearchHomeView: View {  // Renamed to DoctorSearchHomeView
    @StateObject private var viewModel = HomeScreenViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            // Main Content
            VStack(spacing: 0) {
                // Header with Doctor Count
                /*HStack {
                    Text("# \(viewModel.availableDoctorsCount) Doctors available")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 16)
                .padding(.bottom, 12)*/
                
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                        .font(.system(size: 16))
                    
                    TextField("Search doctors...", text: $viewModel.searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .font(.system(size: 16))
                    
                    if !viewModel.searchText.isEmpty {
                        Button(action: {
                            viewModel.clearSearch()
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                                .font(.system(size: 16))
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(.systemGray6))
                .cornerRadius(10)
                .padding(.horizontal)
                .padding(.bottom, 16)
                
                // Add FilterBarView here
                FilterBarView(viewModel: viewModel)
                
                // Doctor List
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 16) {
                        ForEach(viewModel.filteredDoctors) { doctor in
                            HomeDoctorCard(doctor: doctor)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 20)
                }
            }
            .background(Color(.systemBackground))
            
            // Bottom Navigation Bar
            /*VStack(spacing: 0) {
                Divider()
                HStack(spacing: 0) {
                    ForEach(HomeTabItem.allCases, id: \.self) { tab in
                        Button(action: {
                            viewModel.selectedTab = tab
                        }) {
                            VStack(spacing: 4) {
                                Image(systemName: tab.icon)
                                    .font(.system(size: 22))
                                Text(tab.rawValue)
                                    .font(.caption)
                                    .fontWeight(.medium)
                            }
                            .foregroundColor(viewModel.selectedTab == tab ? .blue : .gray)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                        }
                    }
                }
                .padding(.bottom, 8)
                .background(Color.white)
            }*/
            BottomBarView(viewModel: viewModel.bottomBarViewModel)
            //BottomBarView.homeTabs()
            // For a different set of tabs
            /*BottomBarView.customTabs(items: [
                ("Home", "house.fill"),
                ("Search", "magnifyingglass"),
                ("Notifications", "bell.fill"),
                ("Settings", "gearshape.fill")
            ])*/
        }
        .edgesIgnoringSafeArea(.bottom)
    }
}



// MARK: - Preview
struct DoctorSearchHomeView_Previews: PreviewProvider {
    static var previews: some View {
        DoctorSearchHomeView()
    }
}
