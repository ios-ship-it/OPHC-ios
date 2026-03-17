//
//  ProfileContainerView.swift
//  OPHC
//
//  Created by ADMIN on 04/03/26.
//

// ProfileContainerView.swift
import SwiftUI

struct ProfileContainerView: View {
    @EnvironmentObject private var appRootManager: AppRootManager
    @StateObject private var viewModel = ProfileViewModel()
    
    var body: some View {
        ZStack {
            switch viewModel.currentPage {
            case 1:
                P1_ProfileView(viewModel: viewModel)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing),
                        removal: .move(edge: .leading)
                    ))
            case 2:
                P2_UploadReportsView(viewModel: viewModel)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing),
                        removal: .move(edge: .leading)
                    ))
            default:
                EmptyView()
            }
        }
        .animation(.easeInOut, value: viewModel.currentPage)
        .alert("Error", isPresented: $viewModel.showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage)
        }
        .alert("Success", isPresented: $viewModel.showSuccess) {
            Button("OK", role: .cancel) {
                appRootManager.currentState = .update_profile
            }
        } message: {
            Text(viewModel.successMessage)
        }
        .onAppear() {
            if(UserDefaults.standard.value(forKeyPath: "IS_FIRST_PROFILE_VIEW") as? String != "1"){
                UserDefaults.standard.setValue("2", forKeyPath: "FROM_REGISTER")
                UserDefaults.standard.synchronize()
                appRootManager.currentState = .terms
            }
        }
    }
}
