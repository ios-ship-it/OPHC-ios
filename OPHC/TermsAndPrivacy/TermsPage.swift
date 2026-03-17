//
//  TermsPage.swift
//  OPHC
//
//  Created by ADMIN on 09/03/26.
//
import SwiftUI
import Foundation

struct TermsPage: View {
    
    @EnvironmentObject private var appRootManager: AppRootManager
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ProfileViewModel()
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                HStack{
                    // Back Button
                    Button(action: {
                       
                        //dismiss()
                        let from_register = String(describing: UserDefaults.standard.string(forKey: "FROM_REGISTER")!)
                        if(from_register == "1"){
                            appRootManager.currentState = .signup
                        }else{
                            UserDefaults.standard.setValue("1", forKeyPath: "IS_FIRST_PROFILE_VIEW")
                            UserDefaults.standard.synchronize()
                            appRootManager.currentState = .profile
                        }
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(Color(red: 40/255, green: 54/255, blue: 125/255))
                            .padding()
                    }
                    Spacer()
                    Text("Terms and Conditions")
                        .font(.largeTitle)
                        .bold()
                    Spacer()
                    Spacer()
                }
                
                
                Text("""
                    Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.
                    
                    Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.
                    
                    Sed ut perspiciatis unde omnis iste natus error sit voluptatem accusantium doloremque laudantium, totam rem aperiam, eaque ipsa quae ab illo inventore veritatis et quasi architecto beatae vitae dicta sunt explicabo.
                    """)
                    .font(.body)
                    .padding()
            }
            .padding()
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }
    
    
    
}


// MARK: - Preview
struct TermsPage_Previews: PreviewProvider {
    static var previews: some View {
        TermsPage()
    }
}
