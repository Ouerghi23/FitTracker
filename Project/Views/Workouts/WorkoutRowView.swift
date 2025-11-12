//
//  WorkoutRowView.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import SwiftUI

struct WorkoutRowView: View {
    let workout: Workout
    
    var body: some View {
        HStack(spacing: 15) {
            // Icône du type d'entraînement
            ZStack {
                Circle()
                    .fill(colorForType(workout.type))
                    .frame(width: 50, height: 50)
                
                Image(systemName: workout.type.icon)
                    .foregroundColor(.white)
                    .font(.title3)
            }
            
            // Informations
            VStack(alignment: .leading, spacing: 5) {
                Text(workout.title)
                    .font(.headline)
                
                Text(workout.type.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 15) {
                    Label("\(workout.duration) min", systemImage: "clock")
                    Label("\(workout.calories) kcal", systemImage: "flame")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Date
            VStack(alignment: .trailing, spacing: 5) {
                Text(workout.date, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(15)
    }
    
    private func colorForType(_ type: Workout.WorkoutType) -> Color {
        switch type {
        case .cardio: return .red
        case .strength: return .blue
        case .yoga: return .purple
        case .running: return .green
        case .cycling: return .orange
        case .swimming: return .cyan
        case .other: return .gray
        }
    }
}

#Preview {
    WorkoutRowView(workout: Workout(
        userId: "123",
        title: "Séance de course",
        type: .running,
        duration: 30,
        calories: 250,
        date: Date(),
        exercises: ["Course"],
        notes: "Belle séance"
    ))
    .padding()
}
