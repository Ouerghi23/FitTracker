//
//  Exercise.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import Foundation

struct Exercise: Codable, Identifiable {
    let id: Int
    let name: String
    let description: String
    let category: Int
    let muscles: [Int]?
    let equipment: [Int]?
    
    var cleanDescription: String {
        description.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
    }
}

struct ExerciseResponse: Codable {
    let count: Int
    let results: [Exercise]
}

struct ExerciseCategory: Codable, Identifiable {
    let id: Int
    let name: String
}

struct CategoryResponse: Codable {
    let results: [ExerciseCategory]
}
