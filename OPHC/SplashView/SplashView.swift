//
//  SplashView.swift
//  OPHC
//
//  Created by ADMIN on 26/02/26.
//

// SplashView.swift
import SwiftUI

struct SplashView: View {
    @EnvironmentObject private var appRootManager: AppRootManager
    
    var body: some View {
        VStack {
            Image("splash")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            //Text("OPHC")
                //.font(.largeTitle)
                //.fontWeight(.bold)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        // Hide navigation bar for this view
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
        .onAppear {
            // Simulate loading time
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                withAnimation {
                    appRootManager.navigateToFindInfo()
                }
            }
        }
    }
}
struct SplashView_Previews: PreviewProvider {
    static var previews: some View {
        SplashView()
    }
}
