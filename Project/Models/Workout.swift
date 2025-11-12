//
//  Workout.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import Foundation
import FirebaseFirestore

struct Workout: Codable, Identifiable {
    @DocumentID var id: String?
    var userId: String
    var title: String
    var type: WorkoutType
    var duration: Int // en minutes
    var calories: Int
    var date: Date
    var exercises: [String]
    var notes: String
    
    enum WorkoutType: String, Codable, CaseIterable {
        case cardio = "Cardio"
        case strength = "Musculation"
        case yoga = "Yoga"
        case running = "Course"
        case cycling = "Vélo"
        case swimming = "Natation"
        case other = "Autre"
        
        var icon: String {
            switch self {
            case .cardio: return "heart.fill"
            case .strength: return "dumbbell.fill"
            case .yoga: return "figure.mind.and.body"
            case .running: return "figure.run"
            case .cycling: return "bicycle"
            case .swimming: return "figure.pool.swim"
            case .other: return "figure.walk"
            }
        }
        
        var color: String {
            switch self {
            case .cardio: return "red"
            case .strength: return "blue"
            case .yoga: return "purple"
            case .running: return "green"
            case .cycling: return "orange"
            case .swimming: return "cyan"
            case .other: return "gray"
            }
        }
    }
}
