//
//  AuthView.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import SwiftUI

struct AuthView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var isLoginMode = true
    @State private var email = ""
    @State private var password = ""
    @State private var displayName = ""
    @State private var age = ""
    @State private var weight = ""
    @State private var height = ""
    @State private var animateLogo = false
    @State private var showPassword = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 25) {
                    // Logo animé
                    Image(systemName: "figure.run.circle.fill")
                        .font(.system(size: 100))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue, .purple],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .rotationEffect(.degrees(animateLogo ? 360 : 0))
                        .animation(
                            .easeInOut(duration: 2)
                            .repeatForever(autoreverses: false),
                            value: animateLogo
                        )
                        .onAppear {
                            animateLogo = true
                        }
                    
                    Text("FitTrack")
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text(isLoginMode ? "Bienvenue!" : "Créer un compte")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    
                    // Formulaire
                    VStack(spacing: 15) {
                        // Email
                        CustomTextField(
                            icon: "envelope.fill",
                            placeholder: "Email",
                            text: $email
                        )
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        
                        // Mot de passe
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.gray)
                                .frame(width: 30)
                            
                            if showPassword {
                                TextField("Mot de passe", text: $password)
                            } else {
                                SecureField("Mot de passe", text: $password)
                            }
                            
                            Button(action: { showPassword.toggle() }) {
                                Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        
                        // Champs supplémentaires pour l'inscription
                        if !isLoginMode {
                            CustomTextField(
                                icon: "person.fill",
                                placeholder: "Nom complet",
                                text: $displayName
                            )
                            
                            CustomTextField(
                                icon: "calendar",
                                placeholder: "Âge",
                                text: $age
                            )
                            .keyboardType(.numberPad)
                            
                            CustomTextField(
                                icon: "scalemass.fill",
                                placeholder: "Poids (kg)",
                                text: $weight
                            )
                            .keyboardType(.decimalPad)
                            
                            CustomTextField(
                                icon: "ruler.fill",
                                placeholder: "Taille (cm)",
                                text: $height
                            )
                            .keyboardType(.decimalPad)
                        }
                    }
                    .padding(.horizontal)
                    
                    // Message d'erreur
                    if !authViewModel.errorMessage.isEmpty {
                        Text(authViewModel.errorMessage)
                            .foregroundColor(.red)
                            .font(.caption)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                            .transition(.opacity)
                    }
                    
                    // Bouton principal
                    Button(action: handleAuth) {
                        if authViewModel.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Text(isLoginMode ? "Se connecter" : "S'inscrire")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 55)
                    .background(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .foregroundColor(.white)
                    .cornerRadius(15)
                    .padding(.horizontal)
                    .disabled(authViewModel.isLoading)
                    
                    // Changer de mode
                    Button(action: {
                        withAnimation {
                            isLoginMode.toggle()
                            authViewModel.errorMessage = ""
                        }
                    }) {
                        HStack(spacing: 4) {
                            Text(isLoginMode ? "Pas encore de compte?" : "Déjà un compte?")
                                .foregroundColor(.secondary)
                            Text(isLoginMode ? "S'inscrire" : "Se connecter")
                                .foregroundColor(.blue)
                                .fontWeight(.semibold)
                        }
                    }
                }
                .padding(.top, 50)
                .padding(.bottom, 30)
            }
            .navigationBarHidden(true)
        }
    }
    
    private func handleAuth() {
        hideKeyboard()
        
        if isLoginMode {
            authViewModel.signIn(email: email, password: password)
        } else {
            guard let ageInt = Int(age),
                  let weightDouble = Double(weight),
                  let heightDouble = Double(height) else {
                authViewModel.errorMessage = "Veuillez remplir tous les champs correctement"
                return
            }
            
            authViewModel.signUp(
                email: email,
                password: password,
                displayName: displayName,
                age: ageInt,
                weight: weightDouble,
                height: heightDouble
            )
        }
    }
}

// Custom TextField Component
struct CustomTextField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.gray)
                .frame(width: 30)
            
            TextField(placeholder, text: $text)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

// Extension pour cacher le clavier
extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

#Preview {
    AuthView()
        .environmentObject(AuthViewModel())
}
