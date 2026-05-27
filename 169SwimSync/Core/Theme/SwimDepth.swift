//
//  SwimDepth.swift
//  169SwimSync
//
//  Performance rules: one shadow per surface, no blur in scroll lists,
//  compositingGroup() only on static/hero cards, radius ≤ 12.
//

import SwiftUI

// MARK: - Elevation

enum SwimElevation {
    /// Border + gradient fill only — for scrolling lists.
    case list
    /// Single soft shadow — static cards on screen.
    case raised
    /// Stronger shadow — hero / FAB (max 1 per visible block).
    case floating
}

// MARK: - Screen background (static, no animation)

struct SwimScreenBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.97, green: 0.98, blue: 1.0),
                    Color.swimBackground,
                    Color(red: 0.92, green: 0.95, blue: 0.98)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Color.swimActive.opacity(0.07))
                .frame(width: 280, height: 280)
                .offset(x: 120, y: -80)

            Circle()
                .fill(Color.swimDeep.opacity(0.04))
                .frame(width: 220, height: 220)
                .offset(x: -100, y: 320)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Surface shape (reused — no extra layout cost)

struct SwimSurfaceShape: Shape {
    var radius: CGFloat = 16

    func path(in rect: CGRect) -> Path {
        RoundedRectangle(cornerRadius: radius, style: .continuous).path(in: rect)
    }
}

// MARK: - Modifiers

struct SwimSurfaceModifier: ViewModifier {
    var padding: CGFloat = 16
    var radius: CGFloat = 16
    var elevation: SwimElevation = .raised
    var accent: Color? = nil

    func body(content: Content) -> some View {
        let shape = SwimSurfaceShape(radius: radius)

        content
            .padding(padding)
            .background {
                shape
                    .fill(Color.swimGradientCard)
            }
            .overlay {
                shape
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.9),
                                Color.swimBorder
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
            .overlay(alignment: .leading) {
                if let accent {
                    RoundedRectangle(cornerRadius: radius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [accent, accent.opacity(0.6)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 4)
                        .padding(.vertical, 10)
                }
            }
            .modifier(SwimShadowModifier(elevation: elevation, radius: radius))
    }
}

/// Applies at most one shadow; list elevation skips shadow entirely.
struct SwimShadowModifier: ViewModifier {
    let elevation: SwimElevation
    let radius: CGFloat

    func body(content: Content) -> some View {
        switch elevation {
        case .list:
            content
        case .raised:
            content
                .compositingGroup()
                .shadow(color: Color.swimDeep.opacity(0.07), radius: 8, x: 0, y: 4)
        case .floating:
            content
                .compositingGroup()
                .shadow(color: Color.swimDeep.opacity(0.12), radius: 12, x: 0, y: 6)
        }
    }
}

struct SwimGlassCapsuleModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                Capsule(style: .continuous)
                    .fill(Color.swimCard.opacity(0.96))
            )
            .overlay(
                Capsule(style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.8), Color.swimBorder],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1
                    )
            )
            .compositingGroup()
            .shadow(color: Color.swimDeep.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

extension View {
    func swimCard(padding: CGFloat = 16, radius: CGFloat = 16, accent: Color? = nil) -> some View {
        modifier(SwimSurfaceModifier(padding: padding, radius: radius, elevation: .raised, accent: accent))
    }

    func swimListRow(padding: CGFloat = 12, radius: CGFloat = 16, accent: Color? = nil) -> some View {
        modifier(SwimSurfaceModifier(padding: padding, radius: radius, elevation: .list, accent: accent))
    }

    func swimFloatingCard(padding: CGFloat = 16, radius: CGFloat = 20, accent: Color? = nil) -> some View {
        modifier(SwimSurfaceModifier(padding: padding, radius: radius, elevation: .floating, accent: accent))
    }

    func swimScreen() -> some View {
        background(SwimScreenBackground())
    }

    func swimGlassCapsule() -> some View {
        modifier(SwimGlassCapsuleModifier())
    }
}
