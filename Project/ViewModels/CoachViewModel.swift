//
//  CoachViewModel.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

//
//  CoachViewModel.swift
//  Project
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import Foundation
import FirebaseAuth
import FirebaseFirestore

class CoachViewModel: ObservableObject {
    @Published var messages: [CoachMessage] = []
    @Published var isLoading = false
    @Published var errorMessage = ""
    
    private let apiService = CoachAPIService()
    private let db = Firestore.firestore()
    
    // MARK: - Envoyer un message
    func sendMessage(
        content: String,
        context: CoachContext
    ) {
        guard let userId = Auth.auth().currentUser?.uid else {
            errorMessage = "Utilisateur non connecté"
            return
        }
        
        // Ajouter le message de l'utilisateur
        let userMessage = CoachMessage(
            userId: userId,
            content: content,
            isFromUser: true,
            messageType: .text
        )
        
        messages.append(userMessage)
        saveMessage(userMessage)
        
        // Obtenir la réponse du coach
        isLoading = true
        errorMessage = ""
        
        Task {
            do {
                let response = try await apiService.getCoachResponse(
                    userMessage: content,
                    context: context
                )
                
                await MainActor.run {
                    let coachMessage = CoachMessage(
                        userId: userId,
                        content: response,
                        isFromUser: false,
                        messageType: determineMessageType(content: content)
                    )
                    
                    self.messages.append(coachMessage)
                    self.saveMessage(coachMessage)
                    self.isLoading = false
                }
                
            } catch {
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                    errorLog("Erreur coach:", error.localizedDescription)
                }
            }
        }
    }
    
    // MARK: - Charger l'historique
    func loadMessages() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        db.collection("coach_messages")
            .whereField("userId", isEqualTo: userId)
            .order(by: "timestamp", descending: false)
            .limit(to: 50)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    self.errorMessage = error.localizedDescription
                    return
                }
                
                guard let documents = snapshot?.documents else { return }
                
                self.messages = documents.compactMap { doc in
                    try? doc.data(as: CoachMessage.self)
                }
            }
    }
    
    // MARK: - Sauvegarder un message
    private func saveMessage(_ message: CoachMessage) {
        do {
            _ = try db.collection("coach_messages").addDocument(from: message)
        } catch {
            errorLog("Erreur sauvegarde message:", error.localizedDescription)
        }
    }
    
    // MARK: - Déterminer le type de message
    private func determineMessageType(content: String) -> CoachMessage.MessageType {
        let lowercased = content.lowercased()
        
        if lowercased.contains("plan") || lowercased.contains("programme") {
            return .workoutPlan
        } else if lowercased.contains("motiv") || lowercased.contains("encourage") {
            return .motivation
        } else if lowercased.contains("analys") || lowercased.contains("performance") {
            return .analysis
        } else if lowercased.contains("conseil") || lowercased.contains("tip") {
            return .tip
        }
        
        return .text
    }
    
    // MARK: - Effacer l'historique
    func clearHistory() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        db.collection("coach_messages")
            .whereField("userId", isEqualTo: userId)
            .getDocuments { snapshot, error in
                guard let documents = snapshot?.documents else { return }
                
                for document in documents {
                    document.reference.delete()
                }
                
                successLog("Historique effacé")
            }
        
        messages.removeAll()
    }
    
    // MARK: - Message de bienvenue
    func sendWelcomeMessage(userName: String) {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        let welcomeText = """
        Salut \(userName) ! 👋
        
        Je suis ton coach personnel FitCoach ! 💪
        
        Je suis là pour t'aider à:
        • Créer des programmes d'entraînement personnalisés
        • Analyser tes performances
        • Te motiver au quotidien
        • Répondre à toutes tes questions fitness
        
        Comment puis-je t'aider aujourd'hui ? 🚀
        """
        
        let welcomeMessage = CoachMessage(
            userId: userId,
            content: welcomeText,
            isFromUser: false,
            messageType: .motivation
        )
        
        messages.append(welcomeMessage)
        saveMessage(welcomeMessage)
    }
}
