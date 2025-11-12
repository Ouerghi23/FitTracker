//
//  StatsView.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import SwiftUI
import Charts

struct StatsView: View {
    @StateObject private var workoutViewModel = WorkoutViewModel()
    @State private var selectedPeriod: StatsPeriod = .week
    @State private var animateCharts = false
    
    enum StatsPeriod: String, CaseIterable {
        case week = "Semaine"
        case month = "Mois"
        case year = "Année"
    }
    
    var workoutsByType: [Workout.WorkoutType: Int] {
        Dictionary(grouping: workoutViewModel.workouts, by: { $0.type })
            .mapValues { $0.count }
    }
    
    var totalWorkouts: Int {
        workoutViewModel.workouts.count
    }
    
    var totalCalories: Int {
        workoutViewModel.workouts.reduce(0) { $0 + $1.calories }
    }
    
    var totalDuration: Int {
        workoutViewModel.workouts.reduce(0) { $0 + $1.duration }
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
                        // Sélecteur de période
                        Picker("Période", selection: $selectedPeriod) {
                            ForEach(StatsPeriod.allCases, id: \.self) { period in
                                Text(period.rawValue).tag(period)
                            }
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        .padding(.horizontal)
                        .padding(.top, 20)
                        
                        // Statistiques globales
                        HStack(spacing: 15) {
                            GlobalStatCard(
                                icon: "dumbbell.fill",
                                value: "\(totalWorkouts)",
                                label: "Entraînements",
                                color: .blue
                            )
                            
                            GlobalStatCard(
                                icon: "flame.fill",
                                value: "\(totalCalories)",
                                label: "Calories",
                                color: .orange
                            )
                        }
                        .padding(.horizontal)
                        .opacity(animateCharts ? 1 : 0)
                        .offset(y: animateCharts ? 0 : 20)
                        
                        HStack(spacing: 15) {
                            GlobalStatCard(
                                icon: "clock.fill",
                                value: "\(totalDuration)",
                                label: "Minutes",
                                color: .purple
                            )
                            
                            GlobalStatCard(
                                icon: "chart.line.uptrend.xyaxis",
                                value: totalWorkouts > 0 ? "\(totalCalories / totalWorkouts)" : "0",
                                label: "Moy. Calories",
                                color: .green
                            )
                        }
                        .padding(.horizontal)
                        .opacity(animateCharts ? 1 : 0)
                        .offset(y: animateCharts ? 0 : 20)
                        
                        // Répartition par type
                        if !workoutsByType.isEmpty {
                            GlassCard(cornerRadius: 20) {
                                VStack(alignment: .leading, spacing: 20) {
                                    Text("Répartition par type")
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    
                                    ForEach(Array(workoutsByType.sorted(by: { $0.value > $1.value })), id: \.key) { type, count in
                                        WorkoutTypeBar(
                                            type: type,
                                            count: count,
                                            total: totalWorkouts,
                                            animate: animateCharts
                                        )
                                    }
                                }
                                .padding()
                            }
                            .padding(.horizontal)
                            .opacity(animateCharts ? 1 : 0)
                            .offset(y: animateCharts ? 0 : 30)
                        }
                        
                        // Message si pas de données
                        if totalWorkouts == 0 {
                            VStack(spacing: 20) {
                                Image(systemName: "chart.bar.fill")
                                    .font(.system(size: 60))
                                    .foregroundColor(.gray)
                                
                                Text("Aucune statistique disponible")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                Text("Commencez à enregistrer vos entraînements pour voir vos statistiques")
                                    .font(.caption)
                                    .foregroundColor(.white.opacity(0.7))
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 40)
                            }
                            .padding(.top, 50)
                        }
                        
                        Spacer(minLength: 50)
                    }
                }
            }
            .navigationTitle("Statistiques")
            .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                animateCharts = true
            }
        }
    }
}

struct GlobalStatCard: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        GlassCard(cornerRadius: 20) {
            VStack(spacing: 15) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(color)
                }
                
                Text(value)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)
                
                Text(label)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 25)
        }
    }
}

struct WorkoutTypeBar: View {
    let type: Workout.WorkoutType
    let count: Int
    let total: Int
    let animate: Bool
    
    var percentage: Double {
        total > 0 ? Double(count) / Double(total) : 0
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: type.icon)
                    .foregroundColor(colorForType(type))
                
                Text(type.rawValue)
                    .font(.subheadline)
                    .foregroundColor(.white)
                
                Spacer()
                
                Text("\(count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white.opacity(0.8))
                
                Text("(\(Int(percentage * 100))%)")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 10)
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(colorForType(type))
                        .frame(
                            width: animate ? geometry.size.width * percentage : 0,
                            height: 10
                        )
                        .animation(.spring(response: 0.8, dampingFraction: 0.8).delay(0.1), value: animate)
                }
            }
            .frame(height: 10)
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

#Preview {
    StatsView()
}
