//
//  MainTabView.swift
//  Project
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // Accueil
            HomeViewWrapper(selectedTab: $selectedTab)  // ← MODIFIÉ
                .tabItem {
                    Label("Accueil", systemImage: selectedTab == 0 ? "house.fill" : "house")
                }
                .tag(0)
            
            // Entraînements
            WorkoutListView()
                .tabItem {
                    Label("Entraînements", systemImage: selectedTab == 1 ? "dumbbell.fill" : "dumbbell")
                }
                .tag(1)
            
            // Coach IA
            CoachView()
                .tabItem {
                    Label("Coach", systemImage: selectedTab == 2 ? "brain.head.profile.fill" : "brain.head.profile")
                }
                .tag(2)
            
            // Statistiques
            StatsView()
                .tabItem {
                    Label("Stats", systemImage: selectedTab == 3 ? "chart.bar.fill" : "chart.bar")
                }
                .tag(3)
            
            // Profil
            ProfileView()
                .tabItem {
                    Label("Profil", systemImage: selectedTab == 4 ? "person.fill" : "person")
                }
                .tag(4)
        }
        .accentColor(.blue)
        .onAppear {
            configureTabBarAppearance()
        }
    }
    
    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color(red: 0.1, green: 0.1, blue: 0.2))
        
        // Couleur des items sélectionnés
        appearance.stackedLayoutAppearance.selected.iconColor = UIColor.systemBlue
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
            .foregroundColor: UIColor.systemBlue
        ]
        
        // Couleur des items non sélectionnés
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor.gray
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
            .foregroundColor: UIColor.gray
        ]
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

// MARK: - HomeView Wrapper (avec accès à selectedTab)
struct HomeViewWrapper: View {
    @Binding var selectedTab: Int
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var workoutViewModel = WorkoutViewModel()
    @State private var showAddWorkout = false
    @State private var animateHeader = false
    @State private var animateStats = false
    @State private var animateWorkouts = false
    @State private var showCelebration = false
    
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
                    
                    // ✨ BOUTON COACH - Navigue vers l'onglet Coach
                    CoachActionButton(selectedTab: $selectedTab)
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
                                
                                Button(action: {
                                    // Naviguer vers l'onglet Entraînements
                                    withAnimation {
                                        selectedTab = 1
                                    }
                                }) {
                                    Text("Tout voir")
                                        .font(.subheadline)
                                        .foregroundColor(.blue)
                                }
                            }
                            .padding(.horizontal)
                            
                            ForEach(Array(workoutViewModel.getRecentWorkouts().enumerated()), id: \.element.id) { index, workout in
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

// MARK: - ✨ Bouton Coach qui change l'onglet
struct CoachActionButton: View {
    @Binding var selectedTab: Int
    @State private var isPressed = false
    @State private var animate = false
    
    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                isPressed = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    selectedTab = 2  // ← Change vers l'onglet Coach
                }
                isPressed = false
            }
        }) {
            HStack(spacing: 15) {
                // Icône Coach avec animation de pulse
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
                    
                    // Animation de pulse
                    Circle()
                        .stroke(Color.purple.opacity(0.3), lineWidth: 2)
                        .frame(width: 60, height: 60)
                        .scaleEffect(animate ? 1.3 : 1.0)
                        .opacity(animate ? 0 : 0.8)
                    
                    Image(systemName: "brain.head.profile")
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 5) {
                        Text("Parler au Coach")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        // Badge "IA"
                        Text("IA")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [.purple, .blue],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                    }
                    
                    Text("Obtiens des conseils personnalisés 💪")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                Image(systemName: "arrow.right.circle.fill")
                    .font(.title2)
                    .foregroundColor(.purple)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.purple.opacity(0.15),
                                Color.blue.opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(
                                LinearGradient(
                                    colors: [.purple.opacity(0.5), .blue.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    )
            )
        }
        .buttonStyle(PlainButtonStyle())
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .onAppear {
            withAnimation(
                .easeInOut(duration: 2)
                .repeatForever(autoreverses: false)
            ) {
                animate = true
            }
        }
    }
}

// MARK: - Components (déjà définis dans HomeView.swift original)
// ProHeaderView, MainProgressCard, StatGlassCard, FloatingActionCard, WorkoutCardPro
// restent identiques à votre code original

#Preview {
    MainTabView()
        .environmentObject(AuthViewModel())
}
