//
//  HomeQuickActionsWidget.swift
//  169SwimSync
//

import SwiftUI

struct HomeQuickActionsWidget: View {
    let onLogSwim: () -> Void
    let onTimer: () -> Void
    let onTemplates: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SwimSectionHeader(title: "Quick actions", subtitle: "Start in one tap")

            HStack(spacing: 12) {
                QuickActionCard(
                    title: "Log swim",
                    subtitle: "Add workout",
                    imageName: HomeImage.swimmer,
                    icon: "plus.circle.fill",
                    gradient: Color.swimGradientActive,
                    action: onLogSwim
                )

                QuickActionCard(
                    title: "Pool timer",
                    subtitle: "Stopwatch",
                    imageName: HomeImage.timer,
                    icon: "timer",
                    gradient: Color.swimGradientDeep,
                    action: onTimer
                )
            }

            Button(action: onTemplates) {
                HStack(spacing: 14) {
                    Image(systemName: "doc.text.fill")
                        .font(.title3)
                        .foregroundColor(.swimActive)
                        .frame(width: 44, height: 44)
                        .background(Color.swimActive.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Workout templates")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.swimDeep)
                        Text("Easy 1500 · Sprint 10×50 · more")
                            .font(.caption)
                            .foregroundColor(.swimMuted)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.swimMuted)
                }
                .swimListRow(padding: 14, radius: 14)
            }
            .buttonStyle(.plain)
        }
    }
}

struct QuickActionCard: View {
    let title: String
    let subtitle: String
    let imageName: String
    let icon: String
    let gradient: LinearGradient
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .bottomLeading) {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity)
                    .frame(height: 110)
                    .clipped()
                    .opacity(0.55)

                LinearGradient(
                    colors: [Color.swimDeep.opacity(0.85), Color.clear],
                    startPoint: .bottom,
                    endPoint: .center
                )

                VStack(alignment: .leading, spacing: 6) {
                    Image(systemName: icon)
                        .font(.title2)
                        .foregroundColor(.white)
                    Text(title)
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.85))
                }
                .padding(12)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 110)
            .background(gradient)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.35), Color.white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .compositingGroup()
            .shadow(color: Color.swimDeep.opacity(0.12), radius: 8, x: 0, y: 4)
        }
        .buttonStyle(.plain)
    }
}
