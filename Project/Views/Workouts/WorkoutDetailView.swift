//
//  WorkoutDetailView.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import SwiftUI
import FirebaseAuth

struct WorkoutDetailView: View {
    let workout: Workout
    @StateObject private var workoutViewModel = WorkoutViewModel()
    @Environment(\.dismiss) var dismiss
    @State private var showDeleteAlert = false
    @State private var animateContent = false
    
    var body: some View {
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
            
            ScrollView {
                VStack(spacing: 25) {
                    // En-tête avec icône
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [colorForType(workout.type), colorForType(workout.type).opacity(0.6)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 120, height: 120)
                                .shadow(color: colorForType(workout.type).opacity(0.4), radius: 20, x: 0, y: 10)
                            
                            Image(systemName: workout.type.icon)
                                .font(.system(size: 50))
                                .foregroundColor(.white)
                        }
                        .scaleEffect(animateContent ? 1.0 : 0.5)
                        .opacity(animateContent ? 1 : 0)
                        
                        VStack(spacing: 8) {
                            Text(workout.title)
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .multilineTextAlignment(.center)
                            
                            Text(workout.type.rawValue)
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(colorForType(workout.type).opacity(0.3))
                                )
                        }
                        .opacity(animateContent ? 1 : 0)
                    }
                    .padding(.top, 30)
                    
                    // Statistiques principales
                    HStack(spacing: 15) {
                        DetailStatCard(
                            icon: "clock.fill",
                            value: "\(workout.duration)",
                            label: "Minutes",
                            color: .blue
                        )
                        
                        DetailStatCard(
                            icon: "flame.fill",
                            value: "\(workout.calories)",
                            label: "Calories",
                            color: .orange
                        )
                        
                        DetailStatCard(
                            icon: "calendar",
                            value: workout.date.formatted(.dateTime.day().month()),
                            label: "Date",
                            color: .purple
                        )
                    }
                    .padding(.horizontal)
                    .opacity(animateContent ? 1 : 0)
                    .offset(y: animateContent ? 0 : 20)
                    
                    // Exercices
                    if !workout.exercises.isEmpty {
                        GlassCard(cornerRadius: 20) {
                            VStack(alignment: .leading, spacing: 15) {
                                Label("Exercices effectués", systemImage: "list.bullet")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                ForEach(workout.exercises, id: \.self) { exercise in
                                    HStack(spacing: 12) {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                        
                                        Text(exercise)
                                            .font(.subheadline)
                                            .foregroundColor(.white.opacity(0.9))
                                        
                                        Spacer()
                                    }
                                    .padding(.vertical, 8)
                                    .padding(.horizontal, 12)
                                    .background(Color.white.opacity(0.05))
                                    .cornerRadius(10)
                                }
                            }
                            .padding()
                        }
                        .padding(.horizontal)
                        .opacity(animateContent ? 1 : 0)
                        .offset(y: animateContent ? 0 : 20)
                    }
                    
                    // Notes
                    if !workout.notes.isEmpty {
                        GlassCard(cornerRadius: 20) {
                            VStack(alignment: .leading, spacing: 12) {
                                Label("Notes", systemImage: "note.text")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                Text(workout.notes)
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.8))
                                    .padding()
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color.white.opacity(0.05))
                                    .cornerRadius(10)
                            }
                            .padding()
                        }
                        .padding(.horizontal)
                        .opacity(animateContent ? 1 : 0)
                        .offset(y: animateContent ? 0 : 20)
                    }
                    
                    // Bouton Supprimer
                    Button(action: { showDeleteAlert = true }) {
                        HStack {
                            Image(systemName: "trash.fill")
                            Text("Supprimer l'entraînement")
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.red)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red.opacity(0.2))
                        .cornerRadius(15)
                    }
                    .padding(.horizontal)
                    .opacity(animateContent ? 1 : 0)
                    
                    Spacer(minLength: 50)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .alert("Supprimer l'entraînement", isPresented: $showDeleteAlert) {
            Button("Annuler", role: .cancel) {}
            Button("Supprimer", role: .destructive) {
                workoutViewModel.deleteWorkout(workout: workout)
                dismiss()
            }
        } message: {
            Text("Êtes-vous sûr de vouloir supprimer cet entraînement ?")
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                animateContent = true
            }
        }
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

struct DetailStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        GlassCard(cornerRadius: 20) {
            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(color)
                }
                
                Text(value)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(label)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
        }
    }
}

#Preview {
    NavigationView {
        WorkoutDetailView(workout: Workout(
            userId: "123",
            title: "Séance de course matinale",
            type: .running,
            duration: 45,
            calories: 380,
            date: Date(),
            exercises: ["Course à pied", "Étirements"],
            notes: "Très bonne séance, beaucoup d'énergie ce matin !"
        ))
    }
}
