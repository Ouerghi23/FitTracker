//
//  EditProfileView.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import SwiftUI

struct EditProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var displayName = ""
    @State private var age = ""
    @State private var weight = ""
    @State private var height = ""
    @State private var weeklyGoal = 3
    @State private var showSaveAnimation = false
    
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
                        // Avatar
                        VStack(spacing: 15) {
                            AvatarView(
                                imageURL: authViewModel.currentUser?.profileImageURL ?? "",
                                size: 100,
                                borderColor: .blue
                            )
                            
                            Text("Modifier la photo")
                                .font(.caption)
                                .foregroundColor(.blue)
                        }
                        .padding(.top, 20)
                        
                        // Formulaire
                        GlassCard(cornerRadius: 20) {
                            VStack(spacing: 20) {
                                CustomInputField(
                                    icon: "person.fill",
                                    placeholder: "Nom complet",
                                    text: $displayName
                                )
                                
                                CustomInputField(
                                    icon: "calendar",
                                    placeholder: "Âge",
                                    text: $age,
                                    keyboardType: .numberPad
                                )
                                
                                CustomInputField(
                                    icon: "scalemass.fill",
                                    placeholder: "Poids (kg)",
                                    text: $weight,
                                    keyboardType: .decimalPad
                                )
                                
                                CustomInputField(
                                    icon: "ruler.fill",
                                    placeholder: "Taille (cm)",
                                    text: $height,
                                    keyboardType: .decimalPad
                                )
                                
                                // Objectif hebdomadaire
                                VStack(alignment: .leading, spacing: 10) {
                                    Label("Objectif hebdomadaire", systemImage: "target")
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.8))
                                    
                                    HStack {
                                        Stepper(
                                            value: $weeklyGoal,
                                            in: 1...7,
                                            label: {
                                                Text("\(weeklyGoal) entraînements")
                                                    .font(.headline)
                                                    .foregroundColor(.white)
                                            }
                                        )
                                    }
                                    .padding()
                                    .background(Color.white.opacity(0.1))
                                    .cornerRadius(12)
                                }
                            }
                            .padding()
                        }
                        .padding(.horizontal)
                        
                        // Bouton Enregistrer
                        PrimaryButton(
                            title: "Enregistrer",
                            icon: "checkmark",
                            action: saveProfile
                        )
                        .padding(.horizontal)
                        
                        Spacer(minLength: 50)
                    }
                }
                
                // Animation de sauvegarde
                if showSaveAnimation {
                    Color.black.opacity(0.4)
                        .edgesIgnoringSafeArea(.all)
                    
                    VStack(spacing: 20) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 80))
                            .foregroundColor(.green)
                            .scaleEffect(showSaveAnimation ? 1.0 : 0.5)
                        
                        Text("Profil mis à jour!")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                    .transition(.scale.combined(with: .opacity))
                }
            }
            .navigationTitle("Éditer le profil")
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
        .onAppear {
            loadUserData()
        }
    }
    
    private func loadUserData() {
        guard let user = authViewModel.currentUser else { return }
        displayName = user.displayName
        age = "\(user.age)"
        weight = "\(user.weight)"
        height = "\(user.height)"
        weeklyGoal = user.weeklyGoal
    }
    
    private func saveProfile() {
        guard var user = authViewModel.currentUser,
              let ageInt = Int(age),
              let weightDouble = Double(weight),
              let heightDouble = Double(height) else {
            return
        }
        
        user.displayName = displayName
        user.age = ageInt
        user.weight = weightDouble
        user.height = heightDouble
        user.weeklyGoal = weeklyGoal
        
        authViewModel.updateUser(user: user)
        
        // Animation de succès
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            showSaveAnimation = true
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation {
                showSaveAnimation = false
            }
            dismiss()
        }
    }
}

// MARK: - Custom Input Field
struct CustomInputField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    var keyboardType: UIKeyboardType = .default
    
    var body: some View {
        HStack(spacing: 15) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Image(systemName: icon)
                    .foregroundColor(.blue)
            }
            
            TextField(placeholder, text: $text)
                .keyboardType(keyboardType)
                .foregroundColor(.white)
                .accentColor(.blue)
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

#Preview {
    EditProfileView()
        .environmentObject(AuthViewModel())
}
