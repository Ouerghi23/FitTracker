//
//  HomeView.swift
//  Project
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var workoutViewModel = WorkoutViewModel()
    @State private var showAddWorkout = false
    @State private var animateHeader = false
    @State private var animateStats = false
    @State private var animateWorkouts = false
    @State private var showCelebration = false
    @State private var selectedTab = 0  // ← AJOUTÉ pour navigation
    
    var progressPercentage: Double {
        let goal = Double(authViewModel.currentUser?.weeklyGoal ?? 3)
        let current = Double(workoutViewModel.getTotalWorkoutsThisWeek())
        return min(current / goal, 1.0)
    }
    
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
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 25) {
                    // En-tête avec avatar
                    ProHeaderView(
                        userName: authViewModel.currentUser?.displayName ?? "",
                        userEmail: authViewModel.currentUser?.email ?? "",
                        avatarURL: authViewModel.currentUser?.profileImageURL ?? ""
                    )
                    .padding(.horizontal)
                    .padding(.top, 20)
                    .opacity(animateHeader ? 1 : 0)
                    .offset(y: animateHeader ? 0 : -20)
                    
                    // Carte de progression principale
                    MainProgressCard(
                        workouts: workoutViewModel.getTotalWorkoutsThisWeek(),
                        goal: authViewModel.currentUser?.weeklyGoal ?? 3,
                        progress: progressPercentage,
                        onComplete: {
                            showCelebration = true
                        }
                    )
                    .padding(.horizontal)
                    .opacity(animateStats ? 1 : 0)
                    .offset(y: animateStats ? 0 : 30)
                    
                    // Statistiques rapides
                    HStack(spacing: 15) {
                        StatGlassCard(
                            icon: "flame.fill",
                            value: "\(workoutViewModel.getTotalCaloriesThisWeek())",
                            label: "Calories",
                            color: .orange
                        )
                        
                        StatGlassCard(
                            icon: "clock.fill",
                            value: "\(workoutViewModel.getTotalDurationThisWeek())",
                            label: "Minutes",
                            color: .blue
                        )
                        
                        StatGlassCard(
                            icon: "bolt.fill",
                            value: "\(workoutViewModel.workouts.count)",
                            label: "Total",
                            color: .yellow
                        )
                    }
                    .padding(.horizontal)
                    .opacity(animateStats ? 1 : 0)
                    .offset(y: animateStats ? 0 : 30)
                    
                    // Bouton Quick Start
                    FloatingActionCard(action: { showAddWorkout = true })
                        .padding(.horizontal)
                        .opacity(animateStats ? 1 : 0)
                    
                    // ✨ NOUVEAU: Bouton Coach
                    CoachActionCard()
                        .padding(.horizontal)
                        .opacity(animateStats ? 1 : 0)
                        .offset(y: animateStats ? 0 : 30)
                    
                    // Derniers entraînements
                    if !workoutViewModel.workouts.isEmpty {
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Text("Activités récentes")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                
                                Spacer()
                                
                                Button(action: {}) {
                                    Text("Tout voir")
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                }
                            }
                            .padding(.horizontal)
                            
                            ForEach(Array(workoutViewModel.getRecentWorkouts().enumerated()), id: \.element.id) { index, workout in
                                NavigationLink(destination: WorkoutDetailView(workout: workout)) {
                                    WorkoutCardPro(workout: workout)
                                        .padding(.horizontal)
                                        .opacity(animateWorkouts ? 1 : 0)
                                        .offset(y: animateWorkouts ? 0 : 20)
                                        .animation(
                                            .spring(response: 0.6, dampingFraction: 0.8)
                                            .delay(Double(index) * 0.1),
                                            value: animateWorkouts
                                        )
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.top, 10)
                    }
                    
                    Spacer(minLength: 100)
                }
                .padding(.bottom, 30)
            }
            
            // FAB
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    FloatingActionButton(icon: "plus", action: { showAddWorkout = true })
                        .padding(.trailing, 25)
                        .padding(.bottom, 25)
                }
            }
        }
        .sheet(isPresented: $showAddWorkout) {
            AddWorkoutView()
                .environmentObject(workoutViewModel)
        }
        .fullScreenCover(isPresented: $showCelebration) {
            CelebrationView()
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                animateHeader = true
            }
            
            withAnimation(.easeOut(duration: 0.6).delay(0.2)) {
                animateStats = true
            }
            
            withAnimation(.easeOut(duration: 0.6).delay(0.4)) {
                animateWorkouts = true
            }
        }
    }
}

// MARK: - En-tête Pro
struct ProHeaderView: View {
    let userName: String
    let userEmail: String
    let avatarURL: String
    
    var body: some View {
        HStack(spacing: 15) {
            AvatarView(
                imageURL: avatarURL,
                size: 60,
                borderColor: .blue,
                showOnlineIndicator: true
            )
            
            VStack(alignment: .leading, spacing: 5) {
                Text("Bonjour 👋")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                
                Text(userName)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            
            Spacer()
            
            IconButton(
                icon: "bell.fill",
                color: .white,
                size: 44,
                action: {}
            )
        }
    }
}

// MARK: - Carte de progression principale
struct MainProgressCard: View {
    let workouts: Int
    let goal: Int
    let progress: Double
    let onComplete: () -> Void
    
    @State private var animatedProgress: Double = 0
    
    var body: some View {
        GlassCard(cornerRadius: 25) {
            VStack(spacing: 20) {
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Objectif hebdomadaire")
                            .font(.headline)
                            .foregroundColor(.white.opacity(0.9))
                        
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text("\(workouts)")
                                .font(.system(size: 42, weight: .bold))
                                .foregroundColor(.white)
                            
                            Text("/ \(goal)")
                                .font(.title3)
                                .foregroundColor(.white.opacity(0.6))
                        }
                        
                        Text("\(Int(progress * 100))% complété")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    Spacer()
                    
                    // Graphique circulaire
                    ZStack {
                        Circle()
                            .stroke(Color.white.opacity(0.2), lineWidth: 8)
                            .frame(width: 80, height: 80)
                        
                        Circle()
                            .trim(from: 0, to: animatedProgress)
                            .stroke(
                                AngularGradient(
                                    colors: [.blue, .purple, .pink, .blue],
                                    center: .center
                                ),
                                style: StrokeStyle(lineWidth: 8, lineCap: .round)
                            )
                            .frame(width: 80, height: 80)
                            .rotationEffect(.degrees(-90))
                        
                        Text("\(Int(animatedProgress * 100))%")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
                
                // Barre de progression
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 10)
                            .fill(
                                LinearGradient(
                                    colors: [.blue, .purple, .pink],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * animatedProgress, height: 8)
                    }
                }
                .frame(height: 8)
            }
            .padding(25)
        }
        .onAppear {
            withAnimation(.spring(response: 1.0, dampingFraction: 0.7)) {
                animatedProgress = progress
            }
            
            if progress >= 1.0 {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    onComplete()
                }
            }
        }
    }
}

// MARK: - Stat Glass Card
struct StatGlassCard: View {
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
                    .font(.title2)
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

// MARK: - Floating Action Card
struct FloatingActionCard: View {
    let action: () -> Void
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
                action()
            }
        }) {
            GradientCard(colors: [.blue, .purple]) {
                HStack(spacing: 15) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 50, height: 50)
                        
                        Image(systemName: "bolt.fill")
                            .font(.title2)
                            .foregroundColor(.white)
                    }
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Quick Start")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Text("Commencer un entraînement")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.8))
                    }
                    
                    Spacer()
                    
                    Image(systemName: "arrow.right")
                        .font(.title3)
                        .foregroundColor(.white)
                }
                .padding(20)
            }
        }
        .scaleEffect(isPressed ? 0.95 : 1.0)
    }
}

// MARK: - ✨ NOUVEAU: Coach Action Card
struct CoachActionCard: View {
    @State private var isPressed = false
    @Environment(\.openURL) var openURL
    
    var body: some View {
        // Note: Pour naviguer vers l'onglet Coach, vous devez passer par MainTabView
        // Cette version ouvre une sheet avec CoachView
        NavigationLink(destination: CoachView()) {
            HStack(spacing: 15) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.purple, .blue],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                        .shadow(color: .purple.opacity(0.5), radius: 10, x: 0, y: 5)
                    
                    Image(systemName: "brain.head.profile")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Parler au Coach")
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text("Obtiens des conseils personnalisés")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                Image(systemName: "arrow.right")
                    .font(.title3)
                    .foregroundColor(.white)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.white.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [.purple.opacity(0.5), .blue.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .onLongPressGesture(minimumDuration: 0.1, pressing: { pressing in
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = pressing
            }
        }, perform: {})
    }
}

// MARK: - Workout Card Pro
struct WorkoutCardPro: View {
    let workout: Workout
    
    var body: some View {
        GlassCard(cornerRadius: 20) {
            HStack(spacing: 15) {
                // Icône
                ZStack {
                    RoundedRectangle(cornerRadius: 15)
                        .fill(
                            LinearGradient(
                                colors: [colorForType(workout.type), colorForType(workout.type).opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: workout.type.icon)
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                // Infos
                VStack(alignment: .leading, spacing: 6) {
                    Text(workout.title)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(workout.type.rawValue)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                    
                    HStack(spacing: 12) {
                        Label("\(workout.duration)min", systemImage: "clock.fill")
                        Label("\(workout.calories)kcal", systemImage: "flame.fill")
                    }
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
                }
                
                Spacer()
                
                // Chevron
                Image(systemName: "chevron.right")
                    .foregroundColor(.white.opacity(0.4))
            }
            .padding(15)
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
    NavigationView {
        HomeView()
            .environmentObject(AuthViewModel())
    }
}
