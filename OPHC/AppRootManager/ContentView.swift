//
//  ContentView.swift
//  OPHC
//
//  Created by ADMIN on 25/02/26.
//

import SwiftUI

/*struct ContentView: View {
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("One Power Health Care")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
*/



struct ContentView: View {
    @EnvironmentObject private var appRootManager: AppRootManager
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Home", systemImage: "house")
                }
                .tag(0)
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
                .tag(1)
        }
        // Hide navigation bar for the entire tab view
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }
}

// Home View with Hidden Navigation
struct HomeView: View {
    var body: some View {
        // Using NavigationView but hiding its bar
        NavigationView {
            List(1..<10) { item in
                NavigationLink(destination:
                    DetailView(item: item)
                        // Hide navigation bar in detail too
                        .navigationBarHidden(true)
                        .navigationBarBackButtonHidden(true)
                ) {
                    Text("Item \(item)")
                }
            }
            .navigationTitle("Home")
            .navigationBarHidden(true) // Hide the navigation bar
            .navigationBarBackButtonHidden(true) // Hide back button
            .toolbar(.hidden) // Alternative: Hide entire toolbar
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

// Detail View with Hidden Navigation
struct DetailView: View {
    let item: Int
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Detail View for Item \(item)")
                .font(.largeTitle)
            
            Text("This view has no navigation bar or back button")
                .foregroundColor(.gray)
            
            // Custom back button if needed
            Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                HStack {
                    Image(systemName: "chevron.left")
                    Text("Custom Back")
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        // Hide navigation elements
        .navigationBarHidden(true)
        .navigationBarBackButtonHidden(true)
    }
}

// Settings View with Hidden Navigation
struct SettingsView: View {
    var body: some View {
        NavigationView {
            Form {
                Section("General") {
                    Text("Setting 1")
                    Text("Setting 2")
                }
                
                Section("Account") {
                    Text("Profile")
                    Text("Privacy")
                }
                
                Section {
                    Button("Reset to Splash") {
                        // This would need environment object
                        // We'll handle this in a separate view
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle("Settings")
            .navigationBarHidden(true) // Hide navigation bar
            .navigationBarBackButtonHidden(true) // Hide back button
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}
