//
//  ContentView.swift
//  Project
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import SwiftUI
import FirebaseAuth

struct ContentView: View {
    @StateObject private var authViewModel = AuthViewModel()
    @State private var isLoading = true
    @State private var showSplash = true
    
    var body: some View {
        ZStack {
            // Contenu principal
            if isLoading {
                SplashScreen()
            } else {
                if authViewModel.isAuthenticated {
                    MainTabView()
                        .environmentObject(authViewModel)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                } else {
                    AuthView()
                        .environmentObject(authViewModel)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                }
            }
        }
        .animation(.easeInOut(duration: 0.5), value: isLoading)
        .animation(.easeInOut(duration: 0.5), value: authViewModel.isAuthenticated)
        .onAppear {
            initializeApp()
        }
    }
    
    private func initializeApp() {
        // Vérifier le statut d'authentification
        authViewModel.checkAuthStatus()
        
        // Simuler un délai de splash screen (minimum 1.5 secondes pour UX)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeOut(duration: 0.5)) {
                isLoading = false
            }
        }
    }
}

// MARK: - Splash Screen
struct SplashScreen: View {
    @State private var scale: CGFloat = 0.5
    @State private var opacity: Double = 0
    @State private var rotation: Double = 0
    
    var body: some View {
        ZStack {
            // Fond dégradé animé
            LinearGradient(
                colors: [
                    Color(red: 0.1, green: 0.1, blue: 0.2),
                    Color(red: 0.05, green: 0.05, blue: 0.15),
                    Color(red: 0.15, green: 0.1, blue: 0.25)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 30) {
                // Logo avec animation
                ZStack {
                    // Cercles animés en arrière-plan
                    ForEach(0..<3) { index in
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.blue.opacity(0.3),
                                        Color.purple.opacity(0.3)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                            .frame(
                                width: 120 + CGFloat(index * 30),
                                height: 120 + CGFloat(index * 30)
                            )
                            .scaleEffect(scale)
                            .opacity(opacity * (1.0 - Double(index) * 0.3))
                    }
                    
                    // Icône principale
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.blue.opacity(0.8),
                                        Color.purple.opacity(0.8)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 120, height: 120)
                            .shadow(
                                color: Color.blue.opacity(0.5),
                                radius: 20,
                                x: 0,
                                y: 10
                            )
                        
                        Image(systemName: "figure.run.circle.fill")
                            .font(.system(size: 60))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.white, .white.opacity(0.8)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .rotationEffect(.degrees(rotation))
                    }
                    .scaleEffect(scale)
                    .opacity(opacity)
                }
                
                // Nom de l'app
                VStack(spacing: 8) {
                    Text("FitTrack")
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, .white.opacity(0.8)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .opacity(opacity)
                    
                    Text("Suivez votre progression")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                        .opacity(opacity)
                }
                .offset(y: opacity == 1 ? 0 : 20)
                
                // Loading indicator
                VStack(spacing: 15) {
                    DotsLoadingIndicator()
                        .opacity(opacity)
                    
                    Text("Chargement...")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                        .opacity(opacity)
                }
                .padding(.top, 40)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.8, dampingFraction: 0.6)) {
                scale = 1.0
                opacity = 1.0
            }
            
            withAnimation(
                .linear(duration: 3)
                .repeatForever(autoreverses: false)
            ) {
                rotation = 360
            }
        }
    }
}

// MARK: - Dots Loading Indicator
struct DotsLoadingIndicator: View {
    @State private var animate = false
    
    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<3) { index in
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 12, height: 12)
                    .scaleEffect(animate ? 1.0 : 0.5)
                    .opacity(animate ? 1.0 : 0.5)
                    .animation(
                        .easeInOut(duration: 0.6)
                        .repeatForever()
                        .delay(Double(index) * 0.2),
                        value: animate
                    )
            }
        }
        .onAppear {
            animate = true
        }
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}
