//
//  SwimDesignSystem.swift
//  169SwimSync
//

import SwiftUI

// MARK: - Section header

struct SwimSectionHeader: View {
    let title: String
    var subtitle: String? = nil
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.title3.weight(.bold))
                    .foregroundColor(.swimDeep)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.swimMuted)
                }
            }
            Spacer()
            if let actionTitle, let action {
                Button(action: action) {
                    Text(actionTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.swimGradientActive)
                }
            }
        }
    }
}

// MARK: - Icon badge (gradient only — no shadow)

struct SwimIconBadge: View {
    let icon: String
    var size: CGFloat = 44
    var gradient: LinearGradient = Color.swimGradientActive

    var body: some View {
        ZStack {
            Circle()
                .fill(gradient)
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.35), Color.clear],
                        startPoint: .topLeading,
                        endPoint: .center
                    )
                )
            Image(systemName: icon)
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundColor(.white)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Metric pill

struct SwimMetricPill: View {
    let icon: String
    let text: String
    var tint: Color = .swimActive

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption2.weight(.semibold))
            Text(text)
                .font(.caption.weight(.medium))
        }
        .foregroundColor(tint)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [tint.opacity(0.14), tint.opacity(0.08)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            Capsule()
                .stroke(tint.opacity(0.2), lineWidth: 0.5)
        )
    }
}

// MARK: - Progress bar

struct SwimProgressBar: View {
    let value: Double
    var tint: Color = .swimActive
    var height: CGFloat = 10

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width * CGFloat(min(max(value, 0), 1))
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(tint.opacity(0.15))
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [tint, tint.opacity(0.65)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(w, height))
            }
        }
        .frame(height: height)
    }
}

// MARK: - Search field

struct SwimSearchField: View {
    let placeholder: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.swimMuted)
            TextField(placeholder, text: $text)
                .foregroundColor(.swimDeep)
            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.swimMuted)
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.swimGradientCard)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.swimBorder, lineWidth: 1)
        )
    }
}

// MARK: - Buttons

struct SwimPrimaryButton: View {
    let title: String
    let icon: String?
    let action: () -> Void

    init(_ title: String, icon: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .foregroundColor(.white)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.swimGradientActive)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.25), Color.clear],
                            startPoint: .top,
                            endPoint: .center
                        )
                    )
                    .allowsHitTesting(false)
            )
            .compositingGroup()
            .shadow(color: Color.swimActive.opacity(0.28), radius: 8, x: 0, y: 4)
        }
    }
}

struct SwimChipButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .foregroundColor(isSelected ? .white : .swimDeep)
                .background {
                    if isSelected {
                        Capsule(style: .continuous).fill(Color.swimGradientActive)
                    } else {
                        Capsule(style: .continuous).fill(Color.swimActive.opacity(0.1))
                    }
                }
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(isSelected ? Color.clear : Color.swimBorder, lineWidth: 1)
                )
        }
    }
}

// MARK: - Empty state

struct SwimEmptyState: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 12) {
            SwimIconBadge(icon: icon, size: 56)
            Text(title)
                .font(.headline)
                .foregroundColor(.swimDeep)
            Text(message)
                .font(.subheadline)
                .foregroundColor(.swimMuted)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(32)
        .swimCard()
    }
}

// MARK: - Panel

struct SwimPanel<Content: View>: View {
    let title: String
    var subtitle: String? = nil
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SwimSectionHeader(title: title, subtitle: subtitle)
            content
        }
        .swimCard()
        .padding(.horizontal)
    }
}

// MARK: - Tab bar

enum SwimTabBarStyle {
    static func apply() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.swimCard)
        appearance.shadowColor = UIColor(Color.swimDeep.opacity(0.1))
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

// MARK: - Navigation bar

enum SwimNavBarStyle {
    static func apply() {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.largeTitleTextAttributes = [
            .foregroundColor: UIColor(Color.swimDeep)
        ]
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor(Color.swimDeep)
        ]
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
    }
}
