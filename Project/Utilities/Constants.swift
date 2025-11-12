//
//  Constants.swift
//  Project
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import SwiftUI

// MARK: - App Constants
struct AppConstants {
    
    // MARK: - App Info
    struct App {
        static let name = "FitTrack"
        static let displayName = "FitTrack - Fitness Tracker"
        static let version = "1.0.0"
        static let bundleIdentifier = "com.tekup.project"
        static let supportEmail = "support@fittrack.com"
    }
    
    // MARK: - Firebase Collections
    struct Firebase {
        static let usersCollection = "users"
        static let workoutsCollection = "workouts"
        static let goalsCollection = "goals"
        static let achievementsCollection = "achievements"
    }
    
    // MARK: - API
    struct API {
        static let wgerBaseURL = "https://wger.de/api/v2"
        static let exercisesEndpoint = "/exercise/"
        static let categoriesEndpoint = "/exercisecategory/"
        static let musclesEndpoint = "/muscle/"
        static let equipmentEndpoint = "/equipment/"
        
        // Timeouts
        static let timeoutInterval: TimeInterval = 30
        static let maxRetries = 3
    }
    
    // MARK: - UI Constants
    struct UI {
        // Corner Radius
        static let smallCornerRadius: CGFloat = 10
        static let mediumCornerRadius: CGFloat = 15
        static let largeCornerRadius: CGFloat = 20
        static let extraLargeCornerRadius: CGFloat = 25
        
        // Spacing
        static let smallSpacing: CGFloat = 8
        static let mediumSpacing: CGFloat = 15
        static let largeSpacing: CGFloat = 20
        static let extraLargeSpacing: CGFloat = 25
        
        // Padding
        static let smallPadding: CGFloat = 10
        static let mediumPadding: CGFloat = 15
        static let largePadding: CGFloat = 20
        static let extraLargePadding: CGFloat = 25
        
        // Sizes
        static let iconSize: CGFloat = 24
        static let smallIconSize: CGFloat = 18
        static let largeIconSize: CGFloat = 32
        static let avatarSize: CGFloat = 80
        static let smallAvatarSize: CGFloat = 40
        static let largeAvatarSize: CGFloat = 120
        
        // Button
        static let buttonHeight: CGFloat = 56
        static let smallButtonHeight: CGFloat = 44
        static let largeButtonHeight: CGFloat = 64
        
        // Animation
        static let animationDuration: Double = 0.3
        static let longAnimationDuration: Double = 0.6
        static let springResponse: Double = 0.6
        static let springDamping: Double = 0.7
        
        // Shadow
        static let shadowRadius: CGFloat = 10
        static let shadowOpacity: Double = 0.1
        static let shadowOffset: CGSize = CGSize(width: 0, height: 5)
    }
    
    // MARK: - Colors
    struct Colors {
        // Primary Colors
        static let primaryBlue = Color(red: 0.2, green: 0.5, blue: 1.0)
        static let primaryPurple = Color(red: 0.6, green: 0.3, blue: 1.0)
        static let primaryPink = Color(red: 1.0, green: 0.4, blue: 0.7)
        
        // Background Colors
        static let backgroundDark = Color(red: 0.05, green: 0.05, blue: 0.15)
        static let backgroundLight = Color(red: 0.1, green: 0.1, blue: 0.2)
        static let backgroundCard = Color(red: 0.15, green: 0.15, blue: 0.25)
        
        // Workout Type Colors
        static let cardioColor = Color.red
        static let strengthColor = Color.blue
        static let yogaColor = Color.purple
        static let runningColor = Color.green
        static let cyclingColor = Color.orange
        static let swimmingColor = Color.cyan
        static let otherColor = Color.gray
        
        // Status Colors
        static let successColor = Color.green
        static let warningColor = Color.orange
        static let errorColor = Color.red
        static let infoColor = Color.blue
        
        // Text Colors
        static let textPrimary = Color.white
        static let textSecondary = Color.white.opacity(0.7)
        static let textTertiary = Color.white.opacity(0.5)
    }
    
    // MARK: - Gradients
    struct Gradients {
        static let primary = LinearGradient(
            colors: [Colors.primaryBlue, Colors.primaryPurple],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let secondary = LinearGradient(
            colors: [Colors.primaryPurple, Colors.primaryPink],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let background = LinearGradient(
            colors: [Colors.backgroundDark, Colors.backgroundLight],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let cardio = LinearGradient(
            colors: [Color.red, Color.red.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let strength = LinearGradient(
            colors: [Color.blue, Color.blue.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        static let yoga = LinearGradient(
            colors: [Color.purple, Color.purple.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
    
    // MARK: - Validation
    struct Validation {
        static let minPasswordLength = 6
        static let maxPasswordLength = 50
        static let minNameLength = 2
        static let maxNameLength = 50
        static let minAge = 13
        static let maxAge = 120
        static let minWeight = 30.0
        static let maxWeight = 300.0
        static let minHeight = 100.0
        static let maxHeight = 250.0
        static let minWeeklyGoal = 1
        static let maxWeeklyGoal = 7
    }
    
    // MARK: - Workout Constants
    struct Workout {
        static let minDuration = 5 // minutes
        static let maxDuration = 120 // minutes
        static let durationStep = 5 // minutes
        
        // Calories par minute selon le type
        static let caloriesPerMinute: [String: Double] = [
            "Cardio": 10.0,
            "Musculation": 7.0,
            "Yoga": 4.0,
            "Course": 12.0,
            "Vélo": 9.0,
            "Natation": 11.0,
            "Autre": 6.0
        ]
    }
    
    // MARK: - User Defaults Keys
    struct UserDefaultsKeys {
        static let isFirstLaunch = "isFirstLaunch"
        static let hasSeenOnboarding = "hasSeenOnboarding"
        static let preferredLanguage = "preferredLanguage"
        static let notificationsEnabled = "notificationsEnabled"
        static let darkModeEnabled = "darkModeEnabled"
        static let lastSyncDate = "lastSyncDate"
    }
    
    // MARK: - Notification Names
    struct NotificationNames {
        static let workoutAdded = Notification.Name("workoutAdded")
        static let workoutDeleted = Notification.Name("workoutDeleted")
        static let workoutUpdated = Notification.Name("workoutUpdated")
        static let goalAchieved = Notification.Name("goalAchieved")
        static let userProfileUpdated = Notification.Name("userProfileUpdated")
    }
    
    // MARK: - Avatar URLs
    struct Avatar {
        static func uiAvatarsURL(name: String) -> String {
            let encodedName = name.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
            return "https://ui-avatars.com/api/?name=\(encodedName)&size=200&background=random&bold=true"
        }
        
        static func gravatarURL(email: String) -> String {
            let hash = email.lowercased().trimmed.md5
            return "https://www.gravatar.com/avatar/\(hash)?d=identicon&s=200"
        }
        
        static let defaultAvatar = "https://ui-avatars.com/api/?name=User&size=200&background=667eea&color=fff"
    }
    
    // MARK: - Error Messages
    struct ErrorMessages {
        // Auth
        static let invalidEmail = "Veuillez entrer une adresse email valide"
        static let weakPassword = "Le mot de passe doit contenir au moins 6 caractères"
        static let emailAlreadyInUse = "Cette adresse email est déjà utilisée"
        static let wrongPassword = "Mot de passe incorrect"
        static let userNotFound = "Aucun utilisateur trouvé avec cette adresse email"
        static let networkError = "Erreur de connexion. Vérifiez votre connexion internet"
        
        // Workout
        static let workoutTitleRequired = "Le titre de l'entraînement est requis"
        static let invalidDuration = "La durée doit être entre \(Workout.minDuration) et \(Workout.maxDuration) minutes"
        
        // Profile
        static let invalidName = "Le nom doit contenir entre \(Validation.minNameLength) et \(Validation.maxNameLength) caractères"
        static let invalidAge = "L'âge doit être entre \(Validation.minAge) et \(Validation.maxAge) ans"
        static let invalidWeight = "Le poids doit être entre \(Validation.minWeight) et \(Validation.maxWeight) kg"
        static let invalidHeight = "La taille doit être entre \(Validation.minHeight) et \(Validation.maxHeight) cm"
        
        // Generic
        static let genericError = "Une erreur est survenue. Veuillez réessayer"
        static let noInternetConnection = "Pas de connexion internet"
    }
    
    // MARK: - Success Messages
    struct SuccessMessages {
        static let workoutAdded = "Entraînement enregistré avec succès!"
        static let workoutDeleted = "Entraînement supprimé"
        static let profileUpdated = "Profil mis à jour avec succès!"
        static let goalAchieved = "🎉 Objectif atteint! Félicitations!"
        static let accountCreated = "Compte créé avec succès!"
        static let passwordReset = "Email de réinitialisation envoyé"
    }
    
    // MARK: - Placeholder Texts
    struct Placeholders {
        static let email = "exemple@email.com"
        static let password = "••••••••"
        static let displayName = "Votre nom complet"
        static let workoutTitle = "Ex: Séance cardio matinale"
        static let workoutNotes = "Ajoutez des notes sur votre entraînement..."
        static let searchExercise = "Rechercher un exercice"
    }
    
    // MARK: - Animation Keys
    struct AnimationKeys {
        static let fadeIn = "fadeIn"
        static let slideIn = "slideIn"
        static let scaleIn = "scaleIn"
        static let bounce = "bounce"
        static let shimmer = "shimmer"
        static let pulse = "pulse"
    }
    
    // MARK: - Stats Periods
    enum StatsPeriod: String, CaseIterable {
        case week = "Semaine"
        case month = "Mois"
        case year = "Année"
        case allTime = "Total"
        
        var days: Int {
            switch self {
            case .week: return 7
            case .month: return 30
            case .year: return 365
            case .allTime: return Int.max
            }
        }
    }
    
    // MARK: - Achievement Thresholds
    struct Achievements {
        static let firstWorkout = 1
        static let beginner = 5
        static let intermediate = 25
        static let advanced = 50
        static let expert = 100
        static let master = 250
        static let legend = 500
        
        static let caloriesBurned500 = 500
        static let caloriesBurned1000 = 1000
        static let caloriesBurned5000 = 5000
        static let caloriesBurned10000 = 10000
    }
    
    // MARK: - Social Media
    struct SocialMedia {
        static let twitter = "https://twitter.com/fittrack"
        static let instagram = "https://instagram.com/fittrack"
        static let facebook = "https://facebook.com/fittrack"
        static let website = "https://fittrack.com"
    }
    
    // MARK: - Support
    struct Support {
        static let email = "support@fittrack.com"
        static let phoneNumber = "+33 1 23 45 67 89"
        static let faqURL = "https://fittrack.com/faq"
        static let privacyPolicyURL = "https://fittrack.com/privacy"
        static let termsOfServiceURL = "https://fittrack.com/terms"
    }
}

// MARK: - Type Aliases
typealias CompletionHandler = () -> Void
typealias SuccessHandler = (Bool) -> Void
typealias ErrorHandler = (Error) -> Void
typealias ResultHandler<T> = (Result<T, Error>) -> Void

// MARK: - Custom Errors
enum FitTrackError: LocalizedError {
    case invalidInput(String)
    case networkError
    case authenticationFailed
    case dataNotFound
    case saveFailed
    case deleteFailed
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidInput(let message):
            return message
        case .networkError:
            return AppConstants.ErrorMessages.networkError
        case .authenticationFailed:
            return "Échec de l'authentification"
        case .dataNotFound:
            return "Données introuvables"
        case .saveFailed:
            return "Échec de l'enregistrement"
        case .deleteFailed:
            return "Échec de la suppression"
        case .unknown:
            return AppConstants.ErrorMessages.genericError
        }
    }
}

// MARK: - Global Helper Functions
func getColorForWorkoutType(_ type: String) -> Color {
    switch type {
    case "Cardio": return AppConstants.Colors.cardioColor
    case "Musculation": return AppConstants.Colors.strengthColor
    case "Yoga": return AppConstants.Colors.yogaColor
    case "Course": return AppConstants.Colors.runningColor
    case "Vélo": return AppConstants.Colors.cyclingColor
    case "Natation": return AppConstants.Colors.swimmingColor
    default: return AppConstants.Colors.otherColor
    }
}

func calculateCalories(type: String, duration: Int) -> Int {
    let rate = AppConstants.Workout.caloriesPerMinute[type] ?? 6.0
    return Int(rate * Double(duration))
}

func formatDate(_ date: Date, format: String = "dd/MM/yyyy") -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = format
    formatter.locale = Locale(identifier: "fr_FR")
    return formatter.string(from: date)
}

func formatTime(_ date: Date, format: String = "HH:mm") -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = format
    return formatter.string(from: date)
}

func formatDuration(minutes: Int) -> String {
    if minutes < 60 {
        return "\(minutes) min"
    } else {
        let hours = minutes / 60
        let remainingMinutes = minutes % 60
        if remainingMinutes == 0 {
            return "\(hours)h"
        } else {
            return "\(hours)h \(remainingMinutes)min"
        }
    }
}

func formatNumber(_ number: Int) -> String {
    let formatter = NumberFormatter()
    formatter.numberStyle = .decimal
    formatter.locale = Locale(identifier: "fr_FR")
    return formatter.string(from: NSNumber(value: number)) ?? "\(number)"
}

// MARK: - Preview Data (DEBUG only)
#if DEBUG
struct PreviewData {
    static let sampleUser = User(
        id: "preview_user",
        email: "john.doe@example.com",
        displayName: "John Doe",
        age: 28,
        weight: 75.0,
        height: 180.0,
        weeklyGoal: 3,
        createdAt: Date()
    )
    
    static let sampleWorkouts: [Workout] = [
        Workout(
            id: "1",
            userId: "preview_user",
            title: "Séance cardio matinale",
            type: .cardio,
            duration: 45,
            calories: 450,
            date: Date(),
            exercises: ["Course sur tapis", "Vélo elliptique"],
            notes: "Très bonne séance!"
        ),
        Workout(
            id: "2",
            userId: "preview_user",
            title: "Musculation jambes",
            type: .strength,
            duration: 60,
            calories: 420,
            date: Date().addingTimeInterval(-86400),
            exercises: ["Squats", "Leg press", "Extensions"],
            notes: "Courbatures garanties!"
        ),
        Workout(
            id: "3",
            userId: "preview_user",
            title: "Yoga relaxant",
            type: .yoga,
            duration: 30,
            calories: 120,
            date: Date().addingTimeInterval(-172800),
            exercises: ["Salutation au soleil", "Postures d'équilibre"],
            notes: "Très relaxant"
        )
    ]
}
#endif

// ✅ Les fonctions debugLog, errorLog, successLog sont maintenant uniquement dans Extensions.swift
