//
//  PrivacyPoliciesPage.swift
//  OPHC
//
//  Created by ADMIN on 09/03/26.
//
import SwiftUI
import Foundation

struct PrivacyPoliciesPage: View {
    
    @EnvironmentObject private var appRootManager: AppRootManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack{
                    // Back Button
                    Button(action: {
                        //dismiss()
                        appRootManager.currentState = .signup
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.title2)
                            .foregroundColor(Color(red: 40/255, green: 54/255, blue: 125/255))
                            .padding()
                    }
                    Spacer()
                    Text("Privacy Policies")
                        .font(.largeTitle)
                        .bold()
                    Spacer()
                    Spacer()
                }
                Text("""
                    Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.
                    
                    Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.
                    
                    At vero eos et accusamus et iusto odio dignissimos ducimus qui blanditiis praesentium voluptatum deleniti atque corrupti quos dolores et quas molestias excepturi sint occaecati cupiditate non provident.
                    """)
                    .font(.body)
                    .padding()
            }
            .padding()
        }
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        //.navigationTitle("Privacy Policies")
        //.navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Preview
struct PrivacyPoliciesPage_Previews: PreviewProvider {
    static var previews: some View {
        PrivacyPoliciesPage()
    }
}
