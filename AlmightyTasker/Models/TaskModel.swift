//
//  TaskModel.swift
//  AlmightyTasker
//

import Foundation
import CoreLocation
import SwiftUI

struct Task: Identifiable, Codable, Equatable {
    var id: UUID
    var title: String
    var description: String
    var dueDate: Date?
    var isCompleted: Bool
    var priority: TaskPriority
    var location: TaskLocation?
    var isLocationBased: Bool
    var notificationEnabled: Bool
    var createdAt: Date
    var tags: [String]
    
    init(
        id: UUID = UUID(),
        title: String,
        description: String = "",
        dueDate: Date? = nil,
        isCompleted: Bool = false,
        priority: TaskPriority = .medium,
        location: TaskLocation? = nil,
        isLocationBased: Bool = false,
        notificationEnabled: Bool = true,
        createdAt: Date = Date(),
        tags: [String] = []
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.dueDate = dueDate
        self.isCompleted = isCompleted
        self.priority = priority
        self.location = location
        self.isLocationBased = isLocationBased
        self.notificationEnabled = notificationEnabled
        self.createdAt = createdAt
        self.tags = tags
    }
}

enum TaskPriority: String, Codable, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case critical = "Critical"
    
    var color: Color {
        switch self {
        case .low:
            return Color(hex: "28a809")
        case .medium:
            return Color(hex: "d17305")
        case .high:
            return Color(hex: "e6053a")
        case .critical:
            return Color(hex: "e6053a")
        }
    }
}

struct TaskLocation: Codable, Equatable {
    var latitude: Double
    var longitude: Double
    var radius: Double
    var name: String
    
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    init(coordinate: CLLocationCoordinate2D, radius: Double = 100.0, name: String = "Location") {
        self.latitude = coordinate.latitude
        self.longitude = coordinate.longitude
        self.radius = radius
        self.name = name
    }
}

// Color extension for hex support
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

