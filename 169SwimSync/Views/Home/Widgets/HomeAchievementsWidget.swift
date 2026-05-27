//
//  HomeAchievementsWidget.swift
//  169SwimSync
//

import SwiftUI

struct HomeAchievementsWidget: View {
    let achievements: [Achievement]

    private var unlocked: Int { achievements.filter(\.isUnlocked).count }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Achievements")
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.swimDeep)
                    Text("\(unlocked) of \(achievements.count) unlocked")
                        .font(.caption)
                        .foregroundColor(.swimMuted)
                }
                Spacer()
                ZStack {
                    Circle()
                        .stroke(Color.swimActive.opacity(0.2), lineWidth: 4)
                        .frame(width: 44, height: 44)
                    Circle()
                        .trim(from: 0, to: achievements.isEmpty ? 0 : CGFloat(unlocked) / CGFloat(achievements.count))
                        .stroke(Color.swimActive, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .frame(width: 44, height: 44)
                        .rotationEffect(.degrees(-90))
                    Text("\(unlocked)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.swimDeep)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(achievements) { item in
                        HomeAchievementTile(achievement: item)
                    }
                }
            }
        }
        .swimCard(padding: 16, radius: 18)
    }
}

struct HomeAchievementTile: View {
    let achievement: Achievement

    var body: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked ? Color.swimActive : Color.swimMuted.opacity(0.2))
                    .frame(width: 48, height: 48)
                Image(systemName: achievement.icon)
                    .font(.title3)
                    .foregroundColor(achievement.isUnlocked ? .white : .swimMuted)
            }
            Text(achievement.title)
                .font(.caption2.weight(.semibold))
                .foregroundColor(achievement.isUnlocked ? .swimDeep : .swimMuted)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(width: 72)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 6)
        .background(achievement.isUnlocked ? Color.swimActive.opacity(0.08) : Color.swimBackground)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(achievement.isUnlocked ? Color.swimActive.opacity(0.3) : Color.swimBorder, lineWidth: 1)
        )
    }
}
