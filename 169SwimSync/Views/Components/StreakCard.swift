//
//  StreakCard.swift
//  169SwimSync
//

import SwiftUI

struct StreakCard: View {
    let streak: Int

    var body: some View {
        HStack(spacing: 18) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.orange, .swimActive],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 56, height: 56)
                Image(systemName: "flame.fill")
                    .font(.title2)
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(streak)")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.swimDeep)
                    Text(streak == 1 ? "day" : "days")
                        .font(.title3.weight(.semibold))
                        .foregroundColor(.swimDeep)
                }
                Text(streak > 0 ? "Keep your streak alive!" : "Swim today to start a streak")
                    .font(.caption)
                    .foregroundColor(.swimMuted)
            }

            Spacer()
            streakDots
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.swimCard)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.orange.opacity(0.12), Color.swimActive.opacity(0.08)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                )
                .shadow(color: Color.swimDeep.opacity(0.06), radius: 8, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.swimBorder, lineWidth: 1)
        )
    }

    private var streakDots: some View {
        VStack(spacing: 4) {
            ForEach(0..<min(max(streak, 1), 7), id: \.self) { i in
                Circle()
                    .fill(i < streak ? Color.orange : Color.clear)
                    .overlay(Circle().stroke(Color.orange.opacity(0.4), lineWidth: i < streak ? 0 : 2))
                    .frame(width: 8, height: 8)
            }
        }
    }
}
