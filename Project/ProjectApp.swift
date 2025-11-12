//
//  ProjectApp.swift
//  Project
//
//  Created by Tekup-mac-9 on 29/10/2025.
//

import SwiftUI
import Firebase

// MARK: - App Delegate
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil
    ) -> Bool {
        // Configuration Firebase
        FirebaseApp.configure()
        
        // Configuration additionnelle
        setupAppearance()
        
        debugLog("Firebase configuré avec succès")
        return true
    }
    
    private func setupAppearance() {
        // Configuration de l'apparence globale
        UINavigationBar.appearance().largeTitleTextAttributes = [
            .foregroundColor: UIColor.white
        ]
        UINavigationBar.appearance().titleTextAttributes = [
            .foregroundColor: UIColor.white
        ]
        UITabBar.appearance().backgroundColor = UIColor(Color(red: 0.1, green: 0.1, blue: 0.2))
        UITabBar.appearance().unselectedItemTintColor = UIColor.gray
    }
}

// MARK: - Main App
@main
struct ProjectApp: App {
    // Delegate pour Firebase
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    // State pour gérer l'app lifecycle
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark) // Force le mode sombre
                .onAppear {
                    debugLog("App lancée avec succès")
                }
        }
        .onChange(of: scenePhase) { oldPhase, newPhase in
            handleScenePhaseChange(newPhase)
        }
    }
    
    private func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .active:
            debugLog("App est active")
        case .inactive:
            debugLog("App est inactive")
        case .background:
            debugLog("App est en arrière-plan")
        @unknown default:
            break
        }
    }
}
