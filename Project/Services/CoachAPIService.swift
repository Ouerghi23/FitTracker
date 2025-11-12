//
//  CoachAPIService.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

//
//  CoachAPIService.swift
//  Project
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import Foundation

class CoachAPIService {
    private let apiKey = "VOTRE_CLE_API_ANTHROPIC" // ⚠️ À remplacer
    private let baseURL = "https://api.anthropic.com/v1/messages"
    private let model = "claude-3-5-sonnet-20241022"
    
    // MARK: - Obtenir une réponse du coach
    func getCoachResponse(
        userMessage: String,
        context: CoachContext
    ) async throws -> String {
        
        // Construction du prompt système
        let systemPrompt = """
        Tu es FitCoach, un coach sportif virtuel expert, motivant et bienveillant.
        
        Ton rôle:
        - Donner des conseils personnalisés basés sur le profil de l'utilisateur
        - Créer des plans d'entraînement adaptés
        - Analyser les performances et suggérer des améliorations
        - Motiver et encourager l'utilisateur
        - Répondre aux questions sur le fitness, la nutrition et la santé
        
        Style de communication:
        - Toujours positif et encourageant
        - Utilise des emojis avec modération (💪 🔥 ⭐ ✨)
        - Sois concis mais informatif (max 200 mots par réponse)
        - Tutoie l'utilisateur
        - Personnalise tes réponses selon son profil
        
        \(context.toPromptContext())
        """
        
        // Construction de la requête
        let requestBody: [String: Any] = [
            "model": model,
            "max_tokens": 1024,
            "system": systemPrompt,
            "messages": [
                [
                    "role": "user",
                    "content": userMessage
                ]
            ]
        ]
        
        // Conversion en JSON
        guard let jsonData = try? JSONSerialization.data(withJSONObject: requestBody) else {
            throw CoachError.invalidRequest
        }
        
        // Configuration de la requête
        guard let url = URL(string: baseURL) else {
            throw CoachError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.httpBody = jsonData
        
        // Envoi de la requête
        let (data, response) = try await URLSession.shared.data(for: request)
        
        // Vérification de la réponse
        guard let httpResponse = response as? HTTPURLResponse else {
            throw CoachError.networkError
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            debugLog("Erreur API:", httpResponse.statusCode)
            if let errorJson = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                debugLog("Détails:", errorJson)
            }
            throw CoachError.apiError(httpResponse.statusCode)
        }
        
        // Parse de la réponse
        let decoder = JSONDecoder()
        let apiResponse = try decoder.decode(ClaudeAPIResponse.self, from: data)
        
        guard let textContent = apiResponse.content.first(where: { $0.type == "text" }) else {
            throw CoachError.invalidResponse
        }
        
        return textContent.text
    }
    
    // MARK: - Suggestions rapides
    func getQuickSuggestions(context: CoachContext) -> [String] {
        var suggestions = [
            "💪 Crée-moi un plan d'entraînement pour cette semaine",
            "📊 Analyse mes performances récentes",
            "🎯 Comment atteindre mon objectif hebdomadaire ?",
            "💡 Donne-moi des conseils de nutrition",
            "🔥 Motive-moi pour mon prochain entraînement !"
        ]
        
        // Suggestions personnalisées selon le contexte
        if context.recentWorkouts.isEmpty {
            suggestions.insert("🚀 Comment démarrer un programme d'entraînement ?", at: 0)
        }
        
        if context.totalWorkouts >= 10 {
            suggestions.append("📈 Comment progresser au niveau supérieur ?")
        }
        
        return suggestions
    }
}

// MARK: - Structures de réponse API
struct ClaudeAPIResponse: Codable {
    let id: String
    let type: String
    let role: String
    let content: [ContentBlock]
    let model: String
    let stopReason: String?
    
    enum CodingKeys: String, CodingKey {
        case id, type, role, content, model
        case stopReason = "stop_reason"
    }
}

struct ContentBlock: Codable {
    let type: String
    let text: String
}

// MARK: - Erreurs personnalisées
enum CoachError: LocalizedError {
    case invalidRequest
    case invalidURL
    case networkError
    case apiError(Int)
    case invalidResponse
    case noAPIKey
    
    var errorDescription: String? {
        switch self {
        case .invalidRequest:
            return "Requête invalide"
        case .invalidURL:
            return "URL invalide"
        case .networkError:
            return "Erreur réseau. Vérifiez votre connexion."
        case .apiError(let code):
            return "Erreur API: \(code)"
        case .invalidResponse:
            return "Réponse invalide de l'API"
        case .noAPIKey:
            return "Clé API manquante"
        }
    }
}
