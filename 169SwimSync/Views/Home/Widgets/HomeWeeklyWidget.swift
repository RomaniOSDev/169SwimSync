//
//  HomeWeeklyWidget.swift
//  169SwimSync
//

import SwiftUI

struct HomeWeeklyWidget: View {
    let current: Int
    let goal: Int
    let progress: Double

    private let radius: CGFloat = 18

    var body: some View {
        HStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 8) {
                    Image(systemName: "flag.checkered")
                        .foregroundColor(.swimActive)
                    Text("Weekly goal")
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.swimDeep)
                }

                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(current)")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.swimDeep)
                    Text("/ \(goal) m")
                        .font(.title3.weight(.medium))
                        .foregroundColor(.swimMuted)
                }

                SwimProgressBar(value: progress, tint: progress >= 1 ? .green : .swimActive, height: 12)

                Text(progress >= 1 ? "Goal reached!" : "\(max(goal - current, 0)) m remaining")
                    .font(.caption.weight(.medium))
                    .foregroundColor(progress >= 1 ? .green : .swimMuted)
            }
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(HomeImage.swimmer)
                .resizable()
                .scaledToFill()
                .frame(width: 110)
                .clipped()
                .opacity(0.9)
        }
        .frame(minHeight: 140)
        .background(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Color.swimGradientCard)
        )
        .overlay(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(Color.swimGradientPanel)
        )
        .overlay(
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.85), Color.swimBorder],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .compositingGroup()
        .shadow(color: Color.swimDeep.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}
