//
//  HomeModel.swift
//  OPHC
//
//  Created by ADMIN on 16/03/26.
//

import Foundation
import SwiftUI

// MARK: - HomeModel
// MARK: - HomeModel
struct HomeDoctor: Identifiable {  // Renamed to HomeDoctor to avoid conflicts
    let id = UUID()
    let name: String
    let qualifications: String
    let specialization: String
    let consultationFee: Int
    let rating: Double
    let ratingCount: Int
    let imageName: String?
    
    // Format rating count as "1.2K" etc.
    var formattedRatingCount: String {
        if ratingCount >= 1000 {
            let kValue = Double(ratingCount) / 1000.0
            return String(format: "%.1fK", kValue)
        }
        return "\(ratingCount)"
    }
    
    // Display rating as stars (always 5 stars in design)
    var starRating: Int {
        return 5
    }
}

// MARK: - Tab Enum
enum HomeTabItem: String, CaseIterable {  // Renamed to HomeTabItem
    case home = "Home"
    case appointment = "Appointment"
    case consultation = "Consultation"
    case profile = "Profile"
    
    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .appointment: return "calendar"
        case .consultation: return "video.fill"
        case .profile: return "person.fill"
        }
    }
}

// Add this enum after the Tab enum
enum FilterOption: String, CaseIterable {
    case specialization = "Specialization"
    case experience = "Experience"
    case language = "Language"
    case ratings = "Ratings"
    case availability = "Availability"
    
    var imageName: String {
        switch self {
        case .specialization:
            return "f1"
        case .experience:
            return "f2"
        case .language:
            return "f3"
        case .ratings:
            return "f4"
        case .availability:
            return "f5"
        }
    }
}
