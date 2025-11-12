//
//  WorkoutListView.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import SwiftUI

struct WorkoutListView: View {
    @StateObject private var viewModel = WorkoutViewModel()
    @State private var showAddWorkout = false
    @State private var searchText = ""
    
    var filteredWorkouts: [Workout] {
        if searchText.isEmpty {
            return viewModel.workouts
        }
        return viewModel.workouts.filter { workout in
            workout.title.localizedCaseInsensitiveContains(searchText) ||
            workout.type.rawValue.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    var body: some View {
        NavigationView {
            Group {
                if viewModel.isLoading {
                    LoadingView()
                } else if viewModel.workouts.isEmpty {
                    EmptyWorkoutsView(action: { showAddWorkout = true })
                } else {
                    List {
                        ForEach(filteredWorkouts) { workout in
                            NavigationLink(destination: WorkoutDetailView(workout: workout)) {
                                WorkoutRowView(workout: workout)
                            }
                        }
                        .onDelete(perform: viewModel.deleteWorkout)
                    }
                    .listStyle(PlainListStyle())
                    .searchable(text: $searchText, prompt: "Rechercher un entraînement")
                }
            }
            .navigationTitle("Entraînements")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddWorkout = true }) {
                        Image(systemName: "plus")
                            .foregroundColor(.blue)
                    }
                }
            }
            .sheet(isPresented: $showAddWorkout) {
                AddWorkoutView()
                    .environmentObject(viewModel)
            }
        }
    }
}

struct EmptyWorkoutsView: View {
    let action: () -> Void
    @State private var animate = false
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "figure.run")
                .font(.system(size: 80))
                .foregroundColor(.gray)
                .scaleEffect(animate ? 1.1 : 1.0)
                .animation(
                    .easeInOut(duration: 1.5)
                    .repeatForever(autoreverses: true),
                    value: animate
                )
            
            Text("Aucun entraînement")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Commencez à suivre vos entraînements")
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button(action: action) {
                Label("Ajouter un entraînement", systemImage: "plus")
                    .fontWeight(.semibold)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
        .padding()
        .onAppear {
            animate = true
        }
    }
}

#Preview {
    WorkoutListView()
}
