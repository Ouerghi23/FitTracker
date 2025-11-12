//
//  ExerciceViewModel.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import Foundation

class ExerciseViewModel: ObservableObject {
    @Published var exercises: [Exercise] = []
    @Published var isLoading = false
    @Published var errorMessage = ""
    
    private let apiService = ExerciseAPIService()
    
    func fetchExercises() {
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                let fetchedExercises = try await apiService.fetchExercises()
                
                await MainActor.run {
                    self.exercises = fetchedExercises
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                }
            }
        }
    }
    
    func searchExercises(by name: String) -> [Exercise] {
        if name.isEmpty {
            return exercises
        }
        return exercises.filter { $0.name.localizedCaseInsensitiveContains(name) }
    }
}
