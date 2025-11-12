//
//  CoachMessage.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//
//
//  CoachMessage.swift
//  Project
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import Foundation
import FirebaseFirestore

struct CoachMessage: Codable, Identifiable {
    @DocumentID var id: String?
    var userId: String
    var content: String
    var isFromUser: Bool
    var timestamp: Date
    var messageType: MessageType
    
    enum MessageType: String, Codable {
        case text = "text"
        case workoutPlan = "workout_plan"
        case motivation = "motivation"
        case analysis = "analysis"
        case tip = "tip"
    }
    
    init(
        id: String? = nil,
        userId: String,
        content: String,
        isFromUser: Bool,
        timestamp: Date = Date(),
        messageType: MessageType = .text
    ) {
        self.id = id
        self.userId = userId
        self.content = content
        self.isFromUser = isFromUser
        self.timestamp = timestamp
        self.messageType = messageType
    }
}

// MARK: - Conversation Context
struct CoachContext: Codable {
    var userName: String
    var age: Int
    var weight: Double
    var height: Double
    var weeklyGoal: Int
    var recentWorkouts: [WorkoutSummary]
    var totalWorkouts: Int
    var totalCalories: Int
    
    struct WorkoutSummary: Codable {
        var type: String
        var duration: Int
        var calories: Int
        var date: String
    }
    
    func toPromptContext() -> String {
        let workoutsDesc = recentWorkouts.map {
            "- \($0.type): \($0.duration)min, \($0.calories)kcal (\($0.date))"
        }.joined(separator: "\n")
        
        return """
        Profil de l'utilisateur:
        - Nom: \(userName)
        - Âge: \(age) ans
        - Poids: \(weight) kg
        - Taille: \(height) cm
        - Objectif hebdomadaire: \(weeklyGoal) entraînements
        - Total d'entraînements: \(totalWorkouts)
        - Total de calories brûlées: \(totalCalories) kcal
        
        Derniers entraînements:
        \(workoutsDesc.isEmpty ? "Aucun entraînement récent" : workoutsDesc)
        """
    }
}
