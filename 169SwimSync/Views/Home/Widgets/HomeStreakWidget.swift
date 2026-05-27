//
//  HomeStreakWidget.swift
//  169SwimSync
//

import SwiftUI

struct HomeStreakWidget: View {
    let streak: Int

    private let radius: CGFloat = 18

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.orange, .swimActive],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(0.35), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .center
                        )
                    )
                VStack(spacing: 0) {
                    Text("\(streak)")
                        .font(.title.weight(.bold))
                        .foregroundColor(.white)
                    Text("days")
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.white.opacity(0.9))
                }
            }
            .frame(width: 64, height: 64)

            VStack(alignment: .leading, spacing: 6) {
                Text("Swim streak")
                    .font(.headline.weight(.semibold))
                    .foregroundColor(.swimDeep)
                Text(streak > 0 ? "You're on fire — don't break the chain!" : "Log a swim today to begin")
                    .font(.caption)
                    .foregroundColor(.swimMuted)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    ForEach(0..<7, id: \.self) { i in
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(i < min(streak, 7) ? Color.orange : Color.swimActive.opacity(0.15))
                            .frame(height: 8)
                    }
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.orange.opacity(0.12), Color.white, Color.swimBackground.opacity(0.5)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .stroke(Color.orange.opacity(0.22), lineWidth: 1)
        )
        .compositingGroup()
        .shadow(color: Color.swimDeep.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}
