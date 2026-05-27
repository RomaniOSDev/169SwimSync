//
//  AchievementsSection.swift
//  169SwimSync
//

import SwiftUI

struct AchievementsSection: View {
    let achievements: [Achievement]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SwimSectionHeader(
                title: "Achievements",
                subtitle: "\(achievements.filter(\.isUnlocked).count) of \(achievements.count) unlocked"
            )

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(achievements) { item in
                        AchievementCell(achievement: item)
                    }
                }
            }
        }
    }
}

struct AchievementCell: View {
    let achievement: Achievement

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? Color.swimActive : Color.swimMuted.opacity(0.25))
                    .frame(width: 52, height: 52)
                Image(systemName: achievement.icon)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(achievement.isUnlocked ? .white : .swimMuted)
            }
            Text(achievement.title)
                .font(.caption2.weight(.semibold))
                .foregroundColor(achievement.isUnlocked ? .swimDeep : .swimMuted)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(width: 76)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(
                    achievement.isUnlocked
                        ? LinearGradient(
                            colors: [Color.swimActive.opacity(0.12), Color.swimActive.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        : LinearGradient(
                            colors: [Color.swimBackground, Color.swimBackground],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(achievement.isUnlocked ? Color.swimActive.opacity(0.35) : Color.swimBorder, lineWidth: 1)
        )
        .opacity(achievement.isUnlocked ? 1 : 0.8)
    }
}
