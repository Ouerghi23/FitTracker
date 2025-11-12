//
//  User.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import Foundation
import FirebaseFirestore

struct User: Codable, Identifiable {
    @DocumentID var id: String?
    var email: String
    var displayName: String
    var age: Int
    var weight: Double
    var height: Double
    var weeklyGoal: Int
    var createdAt: Date
    
    var bmi: Double {
        let heightInMeters = height / 100
        return weight / (heightInMeters * heightInMeters)
    }
    
    var profileImageURL: String {
        return "https://ui-avatars.com/api/?name=\(displayName.replacingOccurrences(of: " ", with: "+"))&size=200&background=random"
    }
}
