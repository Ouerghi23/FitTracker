//
//  ExercicePickerView.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import SwiftUI

struct ExercisePickerView: View {
    @Binding var selectedExercises: [String]
    @ObservedObject var exerciseViewModel: ExerciseViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var searchText = ""
    
    var filteredExercises: [Exercise] {
        if searchText.isEmpty {
            return exerciseViewModel.exercises
        }
        return exerciseViewModel.exercises.filter {
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Fond dégradé
                LinearGradient(
                    colors: [
                        Color(red: 0.1, green: 0.1, blue: 0.2),
                        Color(red: 0.05, green: 0.05, blue: 0.15)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .edgesIgnoringSafeArea(.all)
                
                if exerciseViewModel.isLoading {
                    LoadingView()
                } else {
                    List {
                        ForEach(filteredExercises.prefix(50)) { exercise in
                            ExerciseRowView(
                                exercise: exercise,
                                isSelected: selectedExercises.contains(exercise.name),
                                onTap: {
                                    toggleExercise(exercise.name)
                                }
                            )
                            .listRowBackground(Color.clear)
                        }
                    }
                    .listStyle(PlainListStyle())
                    .searchable(text: $searchText, prompt: "Rechercher un exercice")
                }
            }
            .navigationTitle("Exercices")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Terminé") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
    }
    
    private func toggleExercise(_ exerciseName: String) {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        
        withAnimation {
            if selectedExercises.contains(exerciseName) {
                selectedExercises.removeAll { $0 == exerciseName }
            } else {
                selectedExercises.append(exerciseName)
            }
        }
    }
}

struct ExerciseRowView: View {
    let exercise: Exercise
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 15) {
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.blue : Color.white.opacity(0.1))
                        .frame(width: 40, height: 40)
                    
                    Image(systemName: isSelected ? "checkmark" : "plus")
                        .foregroundColor(isSelected ? .white : .blue)
                        .font(.system(size: 16, weight: .bold))
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(exercise.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                    
                    if !exercise.cleanDescription.isEmpty {
                        Text(exercise.cleanDescription)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.6))
                            .lineLimit(2)
                    }
                }
                
                Spacer()
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(isSelected ? Color.blue.opacity(0.2) : Color.white.opacity(0.05))
            )
        }
    }
}

#Preview {
    ExercisePickerView(
        selectedExercises: .constant([]),
        exerciseViewModel: ExerciseViewModel()
    )
}
