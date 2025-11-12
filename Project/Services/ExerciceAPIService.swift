//
//  ExerciceAPIService.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import Foundation

class ExerciseAPIService {
    private let baseURL = "https://wger.de/api/v2"
    
    func fetchExercises() async throws -> [Exercise] {
        guard let url = URL(string: "\(baseURL)/exercise/?language=2&limit=200") else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(ExerciseResponse.self, from: data)
        
        return response.results
    }
    
    func fetchCategories() async throws -> [ExerciseCategory] {
        guard let url = URL(string: "\(baseURL)/exercisecategory/") else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(CategoryResponse.self, from: data)
        
        return response.results
    }
    
    func fetchExercisesByMuscle(muscleId: Int) async throws -> [Exercise] {
        guard let url = URL(string: "\(baseURL)/exercise/?muscles=\(muscleId)&language=2") else {
            throw URLError(.badURL)
        }
        
        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try JSONDecoder().decode(ExerciseResponse.self, from: data)
        
        return response.results
    }
}
