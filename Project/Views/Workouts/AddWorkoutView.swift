//
//  AddWorkoutView.swift
//  Project
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import SwiftUI
import FirebaseAuth

struct AddWorkoutView: View {
    @EnvironmentObject var workoutViewModel: WorkoutViewModel
    @StateObject private var exerciseViewModel = ExerciseViewModel()
    @Environment(\.dismiss) var dismiss
    
    @State private var title = ""
    @State private var selectedType: Workout.WorkoutType = .cardio
    @State private var duration = 30
    @State private var notes = ""
    @State private var selectedExercises: [String] = []
    @State private var showExercisePicker = false
    @State private var showSuccessAnimation = false
    
    var estimatedCalories: Int {
        // Formule simple: type de workout * durée
        let baseRate: Double
        switch selectedType {
        case .cardio: baseRate = 10
        case .strength: baseRate = 7
        case .yoga: baseRate = 4
        case .running: baseRate = 12
        case .cycling: baseRate = 9
        case .swimming: baseRate = 11
        case .other: baseRate = 6
        }
        return Int(baseRate * Double(duration))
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
                
                ScrollView {
                    VStack(spacing: 25) {
                        // Titre de l'entraînement
                        GlassCard(cornerRadius: 20) {
                            VStack(alignment: .leading, spacing: 15) {
                                Label("Titre de l'entraînement", systemImage: "text.cursor")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.8))
                                
                                TextField("Ex: Séance cardio matinale", text: $title)
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.white.opacity(0.1))
                                    .cornerRadius(12)
                            }
                            .padding()
                        }
                        .padding(.horizontal)
                        
                        // Type d'entraînement
                        GlassCard(cornerRadius: 20) {
                            VStack(alignment: .leading, spacing: 15) {
                                Label("Type d'entraînement", systemImage: "figure.run")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.8))
                                
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                                    ForEach(Workout.WorkoutType.allCases, id: \.self) { type in
                                        WorkoutTypeButton(
                                            type: type,
                                            isSelected: selectedType == type,
                                            action: {
                                                let impact = UIImpactFeedbackGenerator(style: .light)
                                                impact.impactOccurred()
                                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                                    selectedType = type
                                                }
                                            }
                                        )
                                    }
                                }
                            }
                            .padding()
                        }
                        .padding(.horizontal)
                        
                        // Durée
                        GlassCard(cornerRadius: 20) {
                            VStack(spacing: 15) {
                                HStack {
                                    Label("Durée", systemImage: "clock.fill")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.8))
                                    
                                    Spacer()
                                    
                                    Text("\(duration) min")
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.blue)
                                }
                                
                                Slider(value: Binding(
                                    get: { Double(duration) },
                                    set: { duration = Int($0) }
                                ), in: 5...120, step: 5)
                                .accentColor(.blue)
                                
                                HStack {
                                    Text("5 min")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.5))
                                    
                                    Spacer()
                                    
                                    Text("120 min")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.5))
                                }
                            }
                            .padding()
                        }
                        .padding(.horizontal)
                        
                        // Calories estimées
                        GlassCard(cornerRadius: 20) {
                            HStack {
                                Image(systemName: "flame.fill")
                                    .font(.title2)
                                    .foregroundColor(.orange)
                                
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Calories estimées")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.7))
                                    
                                    Text("\(estimatedCalories) kcal")
                                        .font(.title3)
                                        .fontWeight(.bold)
                                        .foregroundColor(.white)
                                }
                                
                                Spacer()
                                
                                Text("~\(Int(Double(estimatedCalories)/Double(duration))) kcal/min")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            .padding()
                        }
                        .padding(.horizontal)
                        
                        // Exercices
                        GlassCard(cornerRadius: 20) {
                            VStack(alignment: .leading, spacing: 15) {
                                HStack {
                                    Label("Exercices", systemImage: "list.bullet")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.8))
                                    
                                    Spacer()
                                    
                                    Button(action: { showExercisePicker = true }) {
                                        HStack(spacing: 5) {
                                            Image(systemName: "plus.circle.fill")
                                            Text("Ajouter")
                                        }
                                        .font(.caption)
                                        .foregroundColor(.blue)
                                    }
                                }
                                
                                if selectedExercises.isEmpty {
                                    Text("Aucun exercice ajouté")
                                        .font(.caption)
                                        .foregroundColor(.white.opacity(0.5))
                                        .frame(maxWidth: .infinity, alignment: .center)
                                        .padding(.vertical, 20)
                                } else {
                                    ForEach(selectedExercises, id: \.self) { exercise in
                                        HStack {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.green)
                                            
                                            Text(exercise)
                                                .font(.subheadline)
                                                .foregroundColor(.white)
                                            
                                            Spacer()
                                            
                                            Button(action: {
                                                withAnimation {
                                                    selectedExercises.removeAll { $0 == exercise }
                                                }
                                            }) {
                                                Image(systemName: "xmark.circle.fill")
                                                    .foregroundColor(.red.opacity(0.7))
                                            }
                                        }
                                        .padding(.vertical, 8)
                                    }
                                }
                            }
                            .padding()
                        }
                        .padding(.horizontal)
                        
                        // Notes
                        GlassCard(cornerRadius: 20) {
                            VStack(alignment: .leading, spacing: 15) {
                                Label("Notes (optionnel)", systemImage: "note.text")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.8))
                                
                                TextEditor(text: $notes)
                                    .frame(height: 100)
                                    .foregroundColor(.white)
                                    .scrollContentBackground(.hidden)
                                    .padding(8)
                                    .background(Color.white.opacity(0.1))
                                    .cornerRadius(12)
                            }
                            .padding()
                        }
                        .padding(.horizontal)
                        
                        // Bouton Enregistrer
                        PrimaryButton(
                            title: "Enregistrer l'entraînement",
                            icon: "checkmark.circle.fill",
                            action: saveWorkout
                        )
                        .padding(.horizontal)
                        .disabled(title.isEmpty)
                        .opacity(title.isEmpty ? 0.5 : 1.0)
                        
                        Spacer(minLength: 50)
                    }
                    .padding(.top, 20)
                }
                
                // Animation de succès
                if showSuccessAnimation {
                    Color.black.opacity(0.4)
                        .edgesIgnoringSafeArea(.all)
                    
                    VStack(spacing: 20) {
                        ZStack {
                            Circle()
                                .fill(
                                    RadialGradient(
                                        colors: [.green.opacity(0.3), .clear],
                                        center: .center,
                                        startRadius: 0,
                                        endRadius: 100
                                    )
                                )
                                .frame(width: 200, height: 200)
                                .scaleEffect(showSuccessAnimation ? 1.5 : 0)
                                .opacity(showSuccessAnimation ? 0 : 1)
                            
                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 80))
                                .foregroundColor(.green)
                                .scaleEffect(showSuccessAnimation ? 1.0 : 0.5)
                        }
                        
                        Text("Entraînement enregistré!")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .opacity(showSuccessAnimation ? 1 : 0)
                    }
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .navigationTitle("Nouvel entraînement")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Annuler") {
                        dismiss()
                    }
                    .foregroundColor(.white)
                }
            }
        }
        .sheet(isPresented: $showExercisePicker) {
            ExercisePickerView(
                selectedExercises: $selectedExercises,
                exerciseViewModel: exerciseViewModel
            )
        }
        .onAppear {
            if exerciseViewModel.exercises.isEmpty {
                exerciseViewModel.fetchExercises()
            }
        }
    }
    
    // ✅ FONCTION CORRIGÉE
    private func saveWorkout() {
        // Récupérer l'ID de l'utilisateur connecté depuis Firebase Auth
        guard let userId = Auth.auth().currentUser?.uid else {
            errorLog("Impossible de récupérer l'ID utilisateur")
            return
        }
        
        // Validation du titre
        guard !title.isEmpty else {
            errorLog("Le titre de l'entraînement est vide")
            return
        }
        
        // Créer l'objet workout
        let workout = Workout(
            userId: userId,
            title: title,
            type: selectedType,
            duration: duration,
            calories: estimatedCalories,
            date: Date(),
            exercises: selectedExercises,
            notes: notes
        )
        
        // Enregistrer dans Firestore
        workoutViewModel.addWorkout(workout: workout)
        
        // Feedback haptique
        let impact = UINotificationFeedbackGenerator()
        impact.notificationOccurred(.success)
        
        // Log de succès
        successLog("Entraînement enregistré:", title)
        
        // Animation de succès
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            showSuccessAnimation = true
        }
        
        // Fermer la vue après 1.5 secondes
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            dismiss()
        }
    }
}

// MARK: - Workout Type Button
struct WorkoutTypeButton: View {
    let type: Workout.WorkoutType
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    Circle()
                        .fill(isSelected ? colorForType(type) : Color.white.opacity(0.1))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: type.icon)
                        .font(.title3)
                        .foregroundColor(isSelected ? .white : colorForType(type))
                }
                
                Text(type.rawValue)
                    .font(.caption)
                    .foregroundColor(.white.opacity(isSelected ? 1.0 : 0.7))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                RoundedRectangle(cornerRadius: 15)
                    .fill(isSelected ? colorForType(type).opacity(0.2) : Color.white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(isSelected ? colorForType(type) : Color.clear, lineWidth: 2)
            )
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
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
    AddWorkoutView()
        .environmentObject(WorkoutViewModel())
}
