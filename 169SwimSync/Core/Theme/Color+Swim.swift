//
//  Color+Swim.swift
//  169SwimSync
//

import SwiftUI

extension Color {
    static let swimBackground = Color(red: 0.956, green: 0.965, blue: 0.980)
    static let swimActive = Color(red: 0.290, green: 0.569, blue: 0.839)
    static let swimDeep = Color(red: 0.082, green: 0.196, blue: 0.329)
    static let swimCard = Color.white
    static let swimMuted = Color(red: 0.55, green: 0.58, blue: 0.64)
    static let swimBorder = Color(red: 0.88, green: 0.91, blue: 0.95)

    static var swimGradientActive: LinearGradient {
        LinearGradient(
            colors: [Color.swimActive, Color.swimActive.opacity(0.75)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var swimGradientDeep: LinearGradient {
        LinearGradient(
            colors: [Color.swimDeep, Color.swimActive.opacity(0.85)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var swimGradientCard: LinearGradient {
        LinearGradient(
            colors: [
                Color.white,
                Color(red: 0.98, green: 0.99, blue: 1.0),
                Color.swimBackground.opacity(0.4)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var swimGradientPanel: LinearGradient {
        LinearGradient(
            colors: [Color.swimActive.opacity(0.06), Color.clear],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
