//
//  CoachView.swift
//  Project
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import SwiftUI

struct CoachView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var coachViewModel = CoachViewModel()
    @StateObject private var workoutViewModel = WorkoutViewModel()
    
    @State private var messageText = ""
    @State private var showSuggestions = true
    @FocusState private var isInputFocused: Bool
    
    var coachContext: CoachContext {
        let user = authViewModel.currentUser
        let recentWorkouts = workoutViewModel.getRecentWorkouts(limit: 5).map {
            CoachContext.WorkoutSummary(
                type: $0.type.rawValue,
                duration: $0.duration,
                calories: $0.calories,
                date: formatWorkoutDate($0.date)  // ← CORRIGÉ
            )
        }
        
        return CoachContext(
            userName: user?.displayName ?? "Athlète",
            age: user?.age ?? 25,
            weight: user?.weight ?? 70,
            height: user?.height ?? 170,
            weeklyGoal: user?.weeklyGoal ?? 3,
            recentWorkouts: recentWorkouts,
            totalWorkouts: workoutViewModel.workouts.count,
            totalCalories: workoutViewModel.workouts.reduce(0) { $0 + $1.calories }
        )
    }
    
    // ✅ Fonction helper pour formater la date
    private func formatWorkoutDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: date)
    }
    
    var quickSuggestions: [String] {
        CoachAPIService().getQuickSuggestions(context: coachContext)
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
                
                VStack(spacing: 0) {
                    // En-tête Coach
                    CoachHeader()
                        .padding(.top, 10)
                    
                    // Messages
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 15) {
                                if coachViewModel.messages.isEmpty {
                                    EmptyCoachView()
                                        .padding(.top, 50)
                                } else {
                                    ForEach(coachViewModel.messages) { message in
                                        MessageBubble(message: message)
                                            .id(message.id)
                                    }
                                }
                                
                                // Indicateur de chargement
                                if coachViewModel.isLoading {
                                    TypingIndicator()
                                        .padding(.vertical, 10)
                                }
                                
                                // Suggestions rapides
                                if showSuggestions && !coachViewModel.isLoading {
                                    QuickSuggestionsView(
                                        suggestions: quickSuggestions,
                                        onSelect: { suggestion in
                                            sendQuickMessage(suggestion)
                                        }
                                    )
                                    .padding(.top, 20)
                                }
                            }
                            .padding()
                        }
                        .onChange(of: coachViewModel.messages.count) { oldValue, newValue in
                            if let lastMessage = coachViewModel.messages.last {
                                withAnimation {
                                    proxy.scrollTo(lastMessage.id, anchor: .bottom)
                                }
                            }
                        }
                    }
                    
                    // Zone de saisie
                    MessageInputBar(
                        text: $messageText,
                        isInputFocused: $isInputFocused,
                        onSend: sendMessage
                    )
                }
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            coachViewModel.loadMessages()
            if coachViewModel.messages.isEmpty {
                coachViewModel.sendWelcomeMessage(
                    userName: authViewModel.currentUser?.displayName ?? "Athlète"
                )
            }
        }
    }
    
    private func sendMessage() {
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        
        showSuggestions = false
        coachViewModel.sendMessage(content: messageText, context: coachContext)
        messageText = ""
        isInputFocused = false
    }
    
    private func sendQuickMessage(_ message: String) {
        showSuggestions = false
        coachViewModel.sendMessage(content: message, context: coachContext)
    }
}

// MARK: - Coach Header
struct CoachHeader: View {
    @StateObject private var coachViewModel = CoachViewModel()
    @State private var showClearAlert = false
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 50, height: 50)
                
                Image(systemName: "brain.head.profile")
                    .font(.title2)
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text("FitCoach")
                    .font(.headline)
                    .foregroundColor(.white)
                
                HStack(spacing: 5) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                    
                    Text("En ligne")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }
            }
            
            Spacer()
            
            Menu {
                Button(action: {
                    // TODO: Partager
                }) {
                    Label("Partager", systemImage: "square.and.arrow.up")
                }
                Button(role: .destructive, action: {
                    showClearAlert = true
                }) {
                    Label("Effacer l'historique", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title3)
                    .foregroundColor(.white)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .alert("Effacer l'historique", isPresented: $showClearAlert) {
            Button("Annuler", role: .cancel) {}
            Button("Effacer", role: .destructive) {
                coachViewModel.clearHistory()
            }
        } message: {
            Text("Êtes-vous sûr de vouloir effacer tout l'historique des conversations ?")
        }
    }
}

// MARK: - Empty Coach View
struct EmptyCoachView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "figure.run.circle.fill")
                .font(.system(size: 80))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.blue, .purple],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            
            Text("Ton coach personnel")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text("Pose-moi n'importe quelle question sur le fitness, la nutrition ou ton entraînement !")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.7))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
    }
}

// MARK: - Message Bubble
struct MessageBubble: View {
    let message: CoachMessage
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            if !message.isFromUser {
                // Avatar du coach
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 35, height: 35)
                    
                    Image(systemName: "brain.head.profile")
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                }
            } else {
                Spacer()
            }
            
            VStack(alignment: message.isFromUser ? .trailing : .leading, spacing: 5) {
                // Bulle de message
                Text(message.content)
                    .font(.subheadline)
                    .foregroundColor(.white)
                    .padding(12)
                    .background(
                        Group {
                            if message.isFromUser {
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                                .opacity(0.8)
                            } else {
                                LinearGradient(
                                    colors: [Color.white.opacity(0.15), Color.white.opacity(0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            }
                        }
                    )
                    .cornerRadius(16)
                    .shadow(
                        color: message.isFromUser ? Color.blue.opacity(0.3) : Color.black.opacity(0.1),
                        radius: 5,
                        x: 0,
                        y: 2
                    )
                
                // Timestamp
                Text(message.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.5))
            }
            .frame(maxWidth: 280, alignment: message.isFromUser ? .trailing : .leading)
            
            if message.isFromUser {
                // Avatar de l'utilisateur
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.2))
                        .frame(width: 35, height: 35)
                    
                    Image(systemName: "person.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.white)
                }
            } else {
                Spacer()
            }
        }
    }
}

// MARK: - Typing Indicator
struct TypingIndicator: View {
    @State private var animate = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            // Avatar du coach
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 35, height: 35)
                
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 18))
                    .foregroundColor(.white)
            }
            
            HStack(spacing: 6) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(Color.white.opacity(0.7))
                        .frame(width: 8, height: 8)
                        .scaleEffect(animate ? 1.0 : 0.5)
                        .opacity(animate ? 1.0 : 0.3)
                        .animation(
                            .easeInOut(duration: 0.6)
                            .repeatForever()
                            .delay(Double(index) * 0.2),
                            value: animate
                        )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color.white.opacity(0.1))
            .cornerRadius(16)
            
            Spacer()
        }
        .onAppear {
            animate = true
        }
    }
}
// MARK: - Message Input Bar
struct MessageInputBar: View {
    @Binding var text: String
    var isInputFocused: FocusState<Bool>.Binding
    let onSend: () -> Void
    
    private var isTextEmpty: Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Champ de saisie avec micro
            HStack(spacing: 12) {
                TextField("Pose ta question...", text: $text, axis: .vertical)
                    .focused(isInputFocused)
                    .foregroundColor(.white)
                    .lineLimit(1...5)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                
                // Bouton micro
                Button(action: {
                    // TODO: Reconnaissance vocale
                    debugLog("Micro cliqué")
                }) {
                    Image(systemName: "mic.fill")
                        .foregroundColor(.white.opacity(0.6))
                        .font(.title3)
                        .padding(.trailing, 12)
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 25)
                    .fill(Color.white.opacity(0.1))
            )
            
            // Bouton d'envoi
            Button(action: {
                let impact = UIImpactFeedbackGenerator(style: .medium)
                impact.impactOccurred()
                onSend()
            }) {
                ZStack {
                    // Background conditionnel
                    if isTextEmpty {
                        Circle()
                            .fill(Color.white.opacity(0.2))
                            .frame(width: 44, height: 44)
                    } else {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.blue, .purple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 44, height: 44)
                            .shadow(color: .blue.opacity(0.4), radius: 10, x: 0, y: 5)
                    }
                    
                    // Icône flèche
                    Image(systemName: "arrow.up")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .disabled(isTextEmpty)
            .scaleEffect(isTextEmpty ? 0.9 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isTextEmpty)
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(
            Color(red: 0.1, green: 0.1, blue: 0.2)
                .ignoresSafeArea(edges: .bottom)
        )
    }
}
#Preview {
    CoachView()
        .environmentObject(AuthViewModel())
}
