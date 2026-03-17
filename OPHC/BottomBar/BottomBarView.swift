//
//  BottomBarView.swift
//  OPHC
//
//  Created by ADMIN on 16/03/26.
//

import Foundation
import SwiftUI
import Combine

// MARK: - Bottom Bar Model
struct BottomBarItem: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let tag: Int
}

// MARK: - Bottom Bar View Model
class BottomBarViewModel: ObservableObject {
    @Published var selectedTab: Int = 0
    let items: [BottomBarItem]
    
    init(items: [BottomBarItem]) {
        self.items = items
    }
    
    func selectTab(index: Int) {
        selectedTab = index
    }
}

// MARK: - Bottom Bar View
struct BottomBarView: View {
    @ObservedObject var viewModel: BottomBarViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: 0) {
                ForEach(Array(viewModel.items.enumerated()), id: \.element.id) { index, item in
                    Button(action: {
                        viewModel.selectTab(index: index)
                    }) {
                        VStack(spacing: 4) {
                            Image(item.icon)
                                .resizable()
                                .frame(width: 25, height: 25)
                                .scaledToFill()
                            Text(item.title)
                                .font(.caption)
                                .fontWeight(.medium)
                        }
                        .foregroundColor(viewModel.selectedTab == index ? Color.init(hex: "579752") : Color.init(hex: "579752").opacity(0.5))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    }
                }
            }
            .padding(.bottom, 8)
            .background(Color.white)
        }
    }
}

// MARK: - Convenience Initializer
extension BottomBarView {
    static func homeTabs() -> BottomBarView {
        let items = [
            BottomBarItem(title: "Home", icon: "home", tag: 0),
            BottomBarItem(title: "Appointment", icon: "f5", tag: 1),
            BottomBarItem(title: "Consultation", icon: "comi", tag: 2),
            BottomBarItem(title: "Profile", icon: "profile", tag: 3)
        ]
        return BottomBarView(viewModel: BottomBarViewModel(items: items))
    }
    
    static func customTabs(items: [(title: String, icon: String)]) -> BottomBarView {
        let barItems = items.enumerated().map { index, item in
            BottomBarItem(title: item.title, icon: item.icon, tag: index)
        }
        return BottomBarView(viewModel: BottomBarViewModel(items: barItems))
    }
}
