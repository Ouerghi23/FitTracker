//
//  AuthViewModel.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

class AuthViewModel: ObservableObject {
    @Published var isAuthenticated = false
    @Published var currentUser: User?
    @Published var errorMessage = ""
    @Published var isLoading = false
    
    private var db = Firestore.firestore()
    
    func checkAuthStatus() {
        if let firebaseUser = Auth.auth().currentUser {
            isAuthenticated = true
            fetchUserData(userId: firebaseUser.uid)
        } else {
            isAuthenticated = false
        }
    }
    
    func signUp(email: String, password: String, displayName: String, age: Int, weight: Double, height: Double) {
        isLoading = true
        errorMessage = ""
        
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
                return
            }
            
            guard let userId = result?.user.uid else {
                self.isLoading = false
                return
            }
            
            let newUser = User(
                id: userId,
                email: email,
                displayName: displayName,
                age: age,
                weight: weight,
                height: height,
                weeklyGoal: 3,
                createdAt: Date()
            )
            
            self.saveUserToFirestore(user: newUser)
        }
    }
    
    func signIn(email: String, password: String) {
        isLoading = true
        errorMessage = ""
        
        Auth.auth().signIn(withEmail: email, password: password) { [weak self] result, error in
            guard let self = self else { return }
            
            if let error = error {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
                return
            }
            
            if let userId = result?.user.uid {
                self.fetchUserData(userId: userId)
            }
        }
    }
    
    func signOut() {
        do {
            try Auth.auth().signOut()
            isAuthenticated = false
            currentUser = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    private func saveUserToFirestore(user: User) {
        do {
            try db.collection("users").document(user.id!).setData(from: user) { [weak self] error in
                guard let self = self else { return }
                
                if let error = error {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                    return
                }
                
                self.currentUser = user
                self.isAuthenticated = true
                self.isLoading = false
            }
        } catch {
            self.errorMessage = error.localizedDescription
            self.isLoading = false
        }
    }
    
    private func fetchUserData(userId: String) {
        db.collection("users").document(userId).getDocument { [weak self] snapshot, error in
            guard let self = self else { return }
            
            if let error = error {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
                return
            }
            
            if let snapshot = snapshot, snapshot.exists {
                do {
                    self.currentUser = try snapshot.data(as: User.self)
                    self.isAuthenticated = true
                } catch {
                    self.errorMessage = error.localizedDescription
                }
            }
            
            self.isLoading = false
        }
    }
    
    func updateUser(user: User) {
        guard let userId = user.id else { return }
        
        do {
            try db.collection("users").document(userId).setData(from: user) { [weak self] error in
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                } else {
                    self?.currentUser = user
                }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
