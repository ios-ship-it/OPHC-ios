//
//  OPHCApp.swift
//  OPHC
//
//  Created by ADMIN on 25/02/26.
//

import SwiftUI

@main
struct OPHCApp: App {
    
    @StateObject private var appRootManager = AppRootManager()
    //private var appRootManager = AppRootManager.shared
    
    @StateObject private var viewModel = RegisterViewModel()
    @StateObject private var profileViewModel = ProfileViewModel()
    
    @StateObject private var updateProfileViewModel = ProfileCreationViewModel()
    
    /*var body: some Scene {
        WindowGroup {
            //ContentView()
            //UpdateProfileView(viewModel: updateProfileViewModel)
        }
    }*/
    var body: some Scene {
            WindowGroup {
                Group {
                    switch appRootManager.currentState {
                    case .splash:
                        SplashView()
                            .environmentObject(appRootManager)
                    case .content:
                        ContentView()
                            .environmentObject(appRootManager)
                    case .login:
                        LoginView()
                            .environmentObject(appRootManager)
                    case .splash_findInfo:
                        FindInfoView()
                            .environmentObject(appRootManager)
                    case .splash_chooseInfo:
                        ChooseInfoView()
                            .environmentObject(appRootManager)
                    case .splash_appointment:
                        EasyAppoinmentInfoView()
                            .environmentObject(appRootManager)
                    case .signup:
                        RegisterView()
                            .environmentObject(appRootManager)
                    case .verify:
                        VerifyCodeView(phoneNumber: viewModel.phoneNumber, isFrom: "")
                            .environmentObject(appRootManager)
                    case .terms:
                        TermsPage()
                            .environmentObject(appRootManager)
                    case .privacy:
                        PrivacyPoliciesPage()
                            .environmentObject(appRootManager)
                    case .profile:
                        ProfileContainerView()
                            .environmentObject(appRootManager)
                    case .update_profile:
                        UpdateProfileView(viewModel: updateProfileViewModel)
                            .environmentObject(appRootManager)
                    
                    }
                }
                .transition(.opacity)
                .animation(.easeInOut, value: appRootManager.currentState)
            }
        }
}
