//
//  FindInfoView.swift
//  OPHC
//
//  Created by ADMIN on 27/02/26.
//

import SwiftUI

struct FindInfoView: View {
    @EnvironmentObject private var appRootManager: AppRootManager
    
    var body: some View {
        VStack {
            Image("splash1")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay {
                    VStack{
                        Text("Find Trusted Doctors")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Reach more patients through secure \nonline consultations. Expand your medical \nexpertise beyond physical boundaries.")
                            .font(.subheadline)
                            .fontWeight(.thin)
                            .lineLimit(3)
                            .multilineTextAlignment(.center)
                        
                        Button(action: {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0) {
                                withAnimation {
                                    appRootManager.navigateToChooseInfo()
                                }
                            }
                        }) {
                            VStack{
                                Text("Next")
                                    .font(.headline)
                                    .fontWeight(.bold)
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
                        
                        .padding(.horizontal)
                        .padding(.top, 10)
                        
                        Text("Skip")
                            .font(.caption)
                            .underline()
                            .onTapGesture {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0) {
                                    withAnimation {
                                        appRootManager.navigateToLogin()
                                    }
                                }
                            }
                    }
                    .padding(.top,250)
                }
            
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        // Hide navigation bar for this view
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        
    }
}
struct SFindInfoView_Previews: PreviewProvider {
    static var previews: some View {
        FindInfoView()
    }
}
