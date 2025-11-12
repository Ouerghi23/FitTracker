//
//  Extensions.swift
//  Project
//
//  Created by Tekup-mac-9 on 12/11/2025.
//

import SwiftUI
import UIKit

// MARK: - Color Extensions
extension Color {
    // Couleurs personnalisées de l'app
    static let primaryBlue = Color(red: 0.2, green: 0.5, blue: 1.0)
    static let primaryPurple = Color(red: 0.6, green: 0.3, blue: 1.0)
    static let backgroundDark = Color(red: 0.05, green: 0.05, blue: 0.15)
    static let backgroundLight = Color(red: 0.1, green: 0.1, blue: 0.2)
    
    // Couleurs pour les types d'entraînement
    static let workoutCardio = Color.red
    static let workoutStrength = Color.blue
    static let workoutYoga = Color.purple
    static let workoutRunning = Color.green
    static let workoutCycling = Color.orange
    static let workoutSwimming = Color.cyan
    
    // Initializer from hex
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    // Convertir en UIColor
    var uiColor: UIColor {
        UIColor(self)
    }
}

// MARK: - View Extensions
extension View {
    // Cacher le clavier
    func dimissKeyboard() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
    
    // Ajouter un tap gesture pour cacher le clavier
    func dismissKeyboardOnTap() -> some View {
        self.onTapGesture {
            hideKeyboard()
        }
    }
    
    // Corner radius pour des coins spécifiques
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
    
    // Placeholder pour TextField
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
    
    // Effet de shimmer (skeleton loading)
    func shimmer(active: Bool = true) -> some View {
        self.modifier(ShimmerModifier(isActive: active))
    }
    
    // Shadow personnalisée
    func cardShadow(color: Color = .black, radius: CGFloat = 10, x: CGFloat = 0, y: CGFloat = 5) -> some View {
        self.shadow(color: color.opacity(0.2), radius: radius, x: x, y: y)
    }
    
    // Bounce animation
    func bounceEffect(trigger: Bool) -> some View {
        self.scaleEffect(trigger ? 1.1 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: trigger)
    }
    
    // Pulse animation
    func pulse(duration: Double = 1.0) -> some View {
        self.modifier(PulseModifier(duration: duration))
    }
    
    // Glassmorphism effect
    func glassBackground(cornerRadius: CGFloat = 20) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.5),
                                        Color.white.opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
            .shadow(color: .black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

// MARK: - RoundedCorner Shape
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Shimmer Modifier
struct ShimmerModifier: ViewModifier {
    let isActive: Bool
    @State private var phase: CGFloat = 0
    
    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    if isActive {
                        LinearGradient(
                            gradient: Gradient(colors: [
                                .clear,
                                .white.opacity(0.3),
                                .clear
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: geometry.size.width * 2)
                        .offset(x: -geometry.size.width + phase * geometry.size.width * 3)
                        .mask(content)
                        .onAppear {
                            withAnimation(
                                .linear(duration: 1.5)
                                .repeatForever(autoreverses: false)
                            ) {
                                phase = 1
                            }
                        }
                    }
                }
            )
    }
}

// MARK: - Pulse Modifier
struct PulseModifier: ViewModifier {
    let duration: Double
    @State private var isPulsing = false
    
    func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing ? 1.05 : 1.0)
            .opacity(isPulsing ? 0.8 : 1.0)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: duration)
                    .repeatForever(autoreverses: true)
                ) {
                    isPulsing = true
                }
            }
    }
}

// MARK: - String Extensions
extension String {
    // Validation email
    var isValidEmail: Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: self)
    }
    
    // Validation mot de passe (min 6 caractères)
    var isValidPassword: Bool {
        return self.count >= 6
    }
    
    // Capitaliser première lettre
    var capitalizedFirstLetter: String {
        return prefix(1).capitalized + dropFirst()
    }
    
    // Supprimer les espaces
    var trimmed: String {
        return self.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    // MD5 Hash (pour Gravatar)
    var md5: String {
        guard let data = self.data(using: .utf8) else { return self }
        var digest = [UInt8](repeating: 0, count: Int(CC_MD5_DIGEST_LENGTH))
        
        #if canImport(CryptoKit)
        if #available(iOS 13.0, *) {
            let hash = Insecure.MD5.hash(data: data)
            return hash.map { String(format: "%02hhx", $0) }.joined()
        }
        #endif
        
        _ = data.withUnsafeBytes { buffer in
            CC_MD5(buffer.baseAddress, CC_LONG(data.count), &digest)
        }
        
        return digest.map { String(format: "%02hhx", $0) }.joined()
    }
    
    // Tronquer avec ellipsis
    func truncate(to length: Int, ellipsis: String = "...") -> String {
        if self.count > length {
            return String(self.prefix(length)) + ellipsis
        }
        return self
    }
}

// Import pour MD5
import CommonCrypto
#if canImport(CryptoKit)
import CryptoKit
#endif

// MARK: - Date Extensions
extension Date {
    // Début de la journée
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }
    
    // Fin de la journée
    var endOfDay: Date {
        var components = DateComponents()
        components.day = 1
        components.second = -1
        return Calendar.current.date(byAdding: components, to: startOfDay)!
    }
    
    // Début de la semaine
    var startOfWeek: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: self)
        return calendar.date(from: components)!
    }
    
    // Fin de la semaine
    var endOfWeek: Date {
        let calendar = Calendar.current
        var components = DateComponents()
        components.weekOfYear = 1
        components.second = -1
        return calendar.date(byAdding: components, to: startOfWeek)!
    }
    
    // Début du mois
    var startOfMonth: Date {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month], from: self)
        return calendar.date(from: components)!
    }
    
    // Fin du mois
    var endOfMonth: Date {
        let calendar = Calendar.current
        var components = DateComponents()
        components.month = 1
        components.second = -1
        return calendar.date(byAdding: components, to: startOfMonth)!
    }
    
    // Est aujourd'hui
    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }
    
    // Est cette semaine
    var isThisWeek: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .weekOfYear)
    }
    
    // Est ce mois
    var isThisMonth: Bool {
        Calendar.current.isDate(self, equalTo: Date(), toGranularity: .month)
    }
    
    // Formater en string
    func formatted(style: DateFormatter.Style = .medium) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = style
        formatter.timeStyle = .none
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: self)
    }
    
    // Format personnalisé
    func formatted(format: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = format
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: self)
    }
    
    // Temps relatif (il y a 2h, etc.)
    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "fr_FR")
        formatter.unitsStyle = .full
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}

// MARK: - Double Extensions
extension Double {
    // Arrondir à n décimales
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
    
    // Formater en string avec n décimales
    func toString(decimals: Int = 2) -> String {
        return String(format: "%.\(decimals)f", self)
    }
}

// MARK: - Int Extensions
extension Int {
    // Formater avec séparateur de milliers
    var formatted: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.locale = Locale(identifier: "fr_FR")
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }
    
    // Pluriel automatique
    func plural(_ singular: String, _ plural: String) -> String {
        return self == 1 ? "\(self) \(singular)" : "\(self) \(plural)"
    }
}

// MARK: - Array Extensions
extension Array {
    // Élément sécurisé
    subscript(safe index: Int) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
    
    // Groupe par clé
    func grouped<Key: Hashable>(by keyPath: KeyPath<Element, Key>) -> [Key: [Element]] {
        return Dictionary(grouping: self, by: { $0[keyPath: keyPath] })
    }
}

// MARK: - Encodable Extensions
extension Encodable {
    // Convertir en Dictionary
    var dictionary: [String: Any]? {
        guard let data = try? JSONEncoder().encode(self) else { return nil }
        return try? JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String: Any]
    }
    
    // Convertir en JSON String
    var jsonString: String? {
        guard let data = try? JSONEncoder().encode(self) else { return nil }
        return String(data: data, encoding: .utf8)
    }
}

// MARK: - UIApplication Extensions
extension UIApplication {
    // Get key window
    var keyWindow: UIWindow? {
        return UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }
    
    // Get safe area insets
    var safeAreaInsets: UIEdgeInsets {
        return keyWindow?.safeAreaInsets ?? .zero
    }
}

// MARK: - Animation Extensions
extension Animation {
    // Animation spring personnalisée
    static func customSpring(duration: Double = 0.6, bounce: Double = 0.3) -> Animation {
        .spring(response: duration, dampingFraction: 1 - bounce)
    }
    
    // Animation bounce
    static var bounce: Animation {
        .spring(response: 0.6, dampingFraction: 0.6)
    }
    
    // Animation smooth
    static var smooth: Animation {
        .spring(response: 0.5, dampingFraction: 1)
    }
}

// MARK: - Binding Extensions
extension Binding {
    // Unwrap optional binding
    func unwrap<T>(_ defaultValue: T) -> Binding<T> where Value == Optional<T> {
        Binding<T>(
            get: { self.wrappedValue ?? defaultValue },
            set: { self.wrappedValue = $0 }
        )
    }
}

// MARK: - CGFloat Extensions
extension CGFloat {
    // Valeurs communes
    static let cornerRadius: CGFloat = 15
    static let cardCornerRadius: CGFloat = 20
    static let buttonHeight: CGFloat = 56
    static let iconSize: CGFloat = 24
    static let spacing: CGFloat = 16
    static let padding: CGFloat = 16
}

// MARK: - Haptic Feedback Helper
struct HapticManager {
    static func impact(style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    static func notification(type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
    
    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
}

// MARK: - Debug Print Helper
func debugLog(_ items: Any..., separator: String = " ", terminator: String = "\n") {
    #if DEBUG
    let output = items.map { "\($0)" }.joined(separator: separator)
    print("🔵 [FitTrack]", output, terminator: terminator)
    #endif
}

func errorLog(_ items: Any..., separator: String = " ", terminator: String = "\n") {
    #if DEBUG
    let output = items.map { "\($0)" }.joined(separator: separator)
    print("🔴 [ERROR]", output, terminator: terminator)
    #endif
}

func successLog(_ items: Any..., separator: String = " ", terminator: String = "\n") {
    #if DEBUG
    let output = items.map { "\($0)" }.joined(separator: separator)
    print("🟢 [SUCCESS]", output, terminator: terminator)
    #endif
}
