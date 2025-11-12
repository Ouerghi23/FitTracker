//
//  Goal.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import Foundation
import FirebaseFirestore

struct Goal: Codable, Identifiable {
    @DocumentID var id: String?
    var userId: String
    var title: String
    var targetValue: Int
    var currentValue: Int
    var type: GoalType
    var deadline: Date
    var isCompleted: Bool
    
    var progress: Double {
        return Double(currentValue) / Double(targetValue)
    }
    
    enum GoalType: String, Codable, CaseIterable {
        case workouts = "Entraînements"
        case calories = "Calories"
        case weight = "Poids"
        case duration = "Durée"
    }
}
