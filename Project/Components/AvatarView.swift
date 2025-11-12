//
//  AvatarView.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import SwiftUI

struct AvatarView: View {
    let imageURL: String
    let size: CGFloat
    let borderColor: Color
    let showOnlineIndicator: Bool
    
    @State private var isLoading = true
    @State private var pulseAnimation = false
    
    init(imageURL: String,
         size: CGFloat = 80,
         borderColor: Color = .blue,
         showOnlineIndicator: Bool = false) {
        self.imageURL = imageURL
        self.size = size
        self.borderColor = borderColor
        self.showOnlineIndicator = showOnlineIndicator
    }
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Avatar principal
            AsyncImage(url: URL(string: imageURL)) { phase in
                switch phase {
                case .empty:
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [borderColor.opacity(0.3), borderColor.opacity(0.6)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        ProgressView()
                            .scaleEffect(1.2)
                    }
                    .frame(width: size, height: size)
                    
                case .success(let image):
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: size, height: size)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [borderColor, borderColor.opacity(0.5)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 3
                                )
                        )
                        .shadow(color: borderColor.opacity(0.3), radius: 10, x: 0, y: 5)
                        .transition(.scale.combined(with: .opacity))
                    
                case .failure(_):
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.gray.opacity(0.3), .gray.opacity(0.6)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Image(systemName: "person.fill")
                            .font(.system(size: size * 0.4))
                            .foregroundColor(.white)
                    }
                    .frame(width: size, height: size)
                    
                @unknown default:
                    EmptyView()
                }
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isLoading)
            
            // Indicateur en ligne
            if showOnlineIndicator {
                Circle()
                    .fill(Color.green)
                    .frame(width: size * 0.25, height: size * 0.25)
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                    )
                    .scaleEffect(pulseAnimation ? 1.1 : 1.0)
                    .animation(
                        .easeInOut(duration: 1.5)
                        .repeatForever(autoreverses: true),
                        value: pulseAnimation
                    )
                    .onAppear {
                        pulseAnimation = true
                    }
            }
        }
    }
}

// MARK: - Avatar avec effet 3D
struct Avatar3DView: View {
    let imageURL: String
    let size: CGFloat
    @State private var rotationAngle: Double = 0
    
    var body: some View {
        AsyncImage(url: URL(string: imageURL)) { phase in
            if let image = phase.image {
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(
                                AngularGradient(
                                    gradient: Gradient(colors: [.blue, .purple, .pink, .blue]),
                                    center: .center,
                                    angle: .degrees(rotationAngle)
                                ),
                                lineWidth: 4
                            )
                    )
                    .shadow(color: .blue.opacity(0.4), radius: 20, x: 0, y: 10)
                    .rotation3DEffect(
                        .degrees(10),
                        axis: (x: 1, y: 0, z: 0)
                    )
                    .onAppear {
                        withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                            rotationAngle = 360
                        }
                    }
            } else {
                Circle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: size, height: size)
            }
        }
    }
}

#Preview {
    VStack(spacing: 40) {
        AvatarView(
            imageURL: "https://ui-avatars.com/api/?name=John+Doe&size=200&background=random",
            size: 120,
            borderColor: .blue,
            showOnlineIndicator: true
        )
        
        Avatar3DView(
            imageURL: "https://ui-avatars.com/api/?name=Jane+Smith&size=200&background=random",
            size: 120
        )
    }
    .padding()
}
