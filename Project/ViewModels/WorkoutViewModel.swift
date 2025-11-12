//
//  WorkoutViewModel.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

class WorkoutViewModel: ObservableObject {
    @Published var workouts: [Workout] = []
    @Published var isLoading = false
    @Published var errorMessage = ""
    
    private var db = Firestore.firestore()
    private var listener: ListenerRegistration?
    
    init() {
        fetchWorkouts()
    }
    
    func fetchWorkouts() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        
        isLoading = true
        
        listener = db.collection("workouts")
            .whereField("userId", isEqualTo: userId)
            .order(by: "date", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }
                
                if let error = error {
                    self.errorMessage = error.localizedDescription
                    self.isLoading = false
                    return
                }
                
                guard let documents = snapshot?.documents else {
                    self.isLoading = false
                    return
                }
                
                self.workouts = documents.compactMap { doc in
                    try? doc.data(as: Workout.self)
                }
                
                self.isLoading = false
            }
    }
    
    func addWorkout(workout: Workout) {
        do {
            _ = try db.collection("workouts").addDocument(from: workout)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
    
    func deleteWorkout(at offsets: IndexSet) {
        offsets.forEach { index in
            let workout = workouts[index]
            if let id = workout.id {
                db.collection("workouts").document(id).delete { [weak self] error in
                    if let error = error {
                        self?.errorMessage = error.localizedDescription
                    }
                }
            }
        }
    }
    
    func deleteWorkout(workout: Workout) {
        guard let id = workout.id else { return }
        
        db.collection("workouts").document(id).delete { [weak self] error in
            if let error = error {
                self?.errorMessage = error.localizedDescription
            }
        }
    }
    
    // Statistiques
    func getTotalWorkoutsThisWeek() -> Int {
        let calendar = Calendar.current
        let now = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: now)!
        
        return workouts.filter { $0.date >= weekAgo }.count
    }
    
    func getTotalCaloriesThisWeek() -> Int {
        let calendar = Calendar.current
        let now = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: now)!
        
        return workouts
            .filter { $0.date >= weekAgo }
            .reduce(0) { $0 + $1.calories }
    }
    
    func getTotalDurationThisWeek() -> Int {
        let calendar = Calendar.current
        let now = Date()
        let weekAgo = calendar.date(byAdding: .day, value: -7, to: now)!
        
        return workouts
            .filter { $0.date >= weekAgo }
            .reduce(0) { $0 + $1.duration }
    }
    
    func getRecentWorkouts(limit: Int = 3) -> [Workout] {
        return Array(workouts.prefix(limit))
    }
    
    deinit {
        listener?.remove()
    }
}
