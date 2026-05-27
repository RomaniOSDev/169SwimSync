//
//  WeeklyGoalCard.swift
//  169SwimSync
//

import SwiftUI

struct WeeklyGoalCard: View {
    let current: Int
    let goal: Int
    let progress: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                SwimIconBadge(icon: "flag.checkered", size: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Weekly goal")
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.swimDeep)
                    Text(goalSubtitle)
                        .font(.caption)
                        .foregroundColor(.swimMuted)
                }
                Spacer()
                Text("\(Int(progress * 100))%")
                    .font(.title3.weight(.bold))
                    .foregroundColor(current >= goal ? .swimActive : .swimDeep)
            }

            SwimProgressBar(value: progress, tint: current >= goal ? .green : .swimActive, height: 12)

            HStack {
                Label("\(current) m swum", systemImage: "drop.fill")
                Spacer()
                Label("\(goal) m target", systemImage: "target")
            }
            .font(.caption.weight(.medium))
            .foregroundColor(.swimMuted)
        }
        .swimCard()
    }

    private var goalSubtitle: String {
        current >= goal ? "Goal reached — great work!" : "\(goal - current) m to go"
    }
}
