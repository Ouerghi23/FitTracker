//
//  ProfileView.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showEditProfile = false
    @State private var showLogoutAlert = false
    @State private var animateAvatar = false
    @State private var animateStats = false
    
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
                    // En-tête avec avatar 3D
                    VStack(spacing: 20) {
                        Avatar3DView(
                            imageURL: authViewModel.currentUser?.profileImageURL ?? "",
                            size: 120
                        )
                        .scaleEffect(animateAvatar ? 1.0 : 0.5)
                        .opacity(animateAvatar ? 1 : 0)
                        
                        VStack(spacing: 8) {
                            Text(authViewModel.currentUser?.displayName ?? "")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                            
                            Text(authViewModel.currentUser?.email ?? "")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                        }
                        .opacity(animateAvatar ? 1 : 0)
                        
                        // Bouton Éditer
                        Button(action: { showEditProfile = true }) {
                            HStack(spacing: 8) {
                                Image(systemName: "pencil")
                                Text("Éditer le profil")
                            }
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 12)
                            .background(
                                Capsule()
                                    .fill(Color.white.opacity(0.2))
                            )
                        }
                    }
                    .padding(.top, 40)
                    
                    // Statistiques utilisateur
                    UserStatsCard(user: authViewModel.currentUser)
                        .padding(.horizontal)
                        .opacity(animateStats ? 1 : 0)
                        .offset(y: animateStats ? 0 : 20)
                    
                    // Informations personnelles
                    PersonalInfoSection(user: authViewModel.currentUser)
                        .padding(.horizontal)
                        .opacity(animateStats ? 1 : 0)
                        .offset(y: animateStats ? 0 : 20)
                    
                    // Objectifs
                    GoalsSection(user: authViewModel.currentUser)
                        .padding(.horizontal)
                        .opacity(animateStats ? 1 : 0)
                        .offset(y: animateStats ? 0 : 20)
                    
                    // Paramètres
                    SettingsSection(onLogout: { showLogoutAlert = true })
                        .padding(.horizontal)
                        .opacity(animateStats ? 1 : 0)
                        .offset(y: animateStats ? 0 : 20)
                    
                    Spacer(minLength: 50)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                animateAvatar = true
            }
            
            withAnimation(.easeOut(duration: 0.6).delay(0.3)) {
                animateStats = true
            }
        }
        .sheet(isPresented: $showEditProfile) {
            EditProfileView()
                .environmentObject(authViewModel)
        }
        .alert("Déconnexion", isPresented: $showLogoutAlert) {
            Button("Annuler", role: .cancel) {}
            Button("Déconnexion", role: .destructive) {
                authViewModel.signOut()
            }
        } message: {
            Text("Êtes-vous sûr de vouloir vous déconnecter ?")
        }
    }
}

// MARK: - User Stats Card
struct UserStatsCard: View {
    let user: User?
    
    var body: some View {
        GlassCard(cornerRadius: 25) {
            HStack(spacing: 0) {
                StatColumn(
                    value: user != nil ? String(format: "%.1f", user!.bmi) : "0",
                    label: "IMC",
                    color: .blue
                )
                
                Divider()
                    .background(Color.white.opacity(0.3))
                    .frame(height: 50)
                
                StatColumn(
                    value: "\(user?.weight ?? 0)",
                    label: "Poids (kg)",
                    color: .purple
                )
                
                Divider()
                    .background(Color.white.opacity(0.3))
                    .frame(height: 50)
                
                StatColumn(
                    value: "\(user?.height ?? 0)",
                    label: "Taille (cm)",
                    color: .pink
                )
            }
            .padding(.vertical, 25)
        }
    }
}

struct StatColumn: View {
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Personal Info Section
struct PersonalInfoSection: View {
    let user: User?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Informations personnelles")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal, 5)
            
            GlassCard(cornerRadius: 20) {
                VStack(spacing: 0) {
                    InfoRow(
                        icon: "person.fill",
                        label: "Nom complet",
                        value: user?.displayName ?? "N/A",
                        color: .blue
                    )
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                        .padding(.horizontal)
                    
                    InfoRow(
                        icon: "envelope.fill",
                        label: "Email",
                        value: user?.email ?? "N/A",
                        color: .green
                    )
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                        .padding(.horizontal)
                    
                    InfoRow(
                        icon: "calendar",
                        label: "Âge",
                        value: "\(user?.age ?? 0) ans",
                        color: .orange
                    )
                }
                .padding()
            }
        }
    }
}

struct InfoRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 45, height: 45)
                
                Image(systemName: icon)
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
                
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
            }
            
            Spacer()
        }
        .padding(.vertical, 8)
    }
}

// MARK: - Goals Section
struct GoalsSection: View {
    let user: User?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Objectifs")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal, 5)
            
            GlassCard(cornerRadius: 20) {
                VStack(spacing: 15) {
                    HStack {
                        Image(systemName: "target")
                            .font(.title2)
                            .foregroundColor(.blue)
                        
                        Text("Objectif hebdomadaire")
                            .font(.headline)
                            .foregroundColor(.white)
                        
                        Spacer()
                        
                        Text("\(user?.weeklyGoal ?? 0)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.blue)
                        
                        Text("entraînements")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Membre depuis")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.6))
                            
                            Text(user?.createdAt ?? Date(), style: .date)
                                .font(.subheadline)
                                .foregroundColor(.white)
                        }
                        
                        Spacer()
                    }
                }
                .padding()
            }
        }
    }
}

// MARK: - Settings Section
struct SettingsSection: View {
    let onLogout: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Paramètres")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .padding(.horizontal, 5)
            
            GlassCard(cornerRadius: 20) {
                VStack(spacing: 0) {
                    SettingRow(
                        icon: "bell.fill",
                        label: "Notifications",
                        color: .orange,
                        action: {}
                    )
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                        .padding(.horizontal)
                    
                    SettingRow(
                        icon: "lock.fill",
                        label: "Confidentialité",
                        color: .purple,
                        action: {}
                    )
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                        .padding(.horizontal)
                    
                    SettingRow(
                        icon: "questionmark.circle.fill",
                        label: "Aide & Support",
                        color: .blue,
                        action: {}
                    )
                    
                    Divider()
                        .background(Color.white.opacity(0.1))
                        .padding(.horizontal)
                    
                    Button(action: onLogout) {
                        HStack(spacing: 15) {
                            ZStack {
                                Circle()
                                    .fill(Color.red.opacity(0.2))
                                    .frame(width: 45, height: 45)
                                
                                Image(systemName: "arrow.right.square.fill")
                                    .foregroundColor(.red)
                            }
                            
                            Text("Déconnexion")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.red)
                            
                            Spacer()
                            
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.3))
                        }
                        .padding(.vertical, 12)
                    }
                }
                .padding()
            }
        }
    }
}

struct SettingRow: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 15) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.2))
                        .frame(width: 45, height: 45)
                    
                    Image(systemName: icon)
                        .foregroundColor(color)
                }
                
                Text(label)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.3))
            }
            .padding(.vertical, 12)
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthViewModel())
}
