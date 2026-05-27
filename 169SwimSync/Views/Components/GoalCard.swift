//
//  GoalCard.swift
//  169SwimSync
//

import SwiftUI

struct GoalCard: View {
    let goal: SwimGoal

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                goalIcon
                VStack(alignment: .leading, spacing: 4) {
                    Text(goal.title)
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.swimDeep)
                    Text(goal.goalType.rawValue)
                        .font(.caption.weight(.medium))
                        .foregroundColor(.swimMuted)
                }
                Spacer()
                statusBadge
            }

            progressBlocks

            if let deadline = goal.deadline {
                HStack(spacing: 6) {
                    Image(systemName: "calendar")
                        .font(.caption)
                    Text("Due \(formattedShortDate(deadline))")
                        .font(.caption.weight(.medium))
                }
                .foregroundColor(.swimMuted)
            }
        }
        .swimListRow(accent: goal.isCompleted ? .green.opacity(0.7) : .swimDeep)
    }

    private var goalIcon: some View {
        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: [Color.swimDeep.opacity(0.18), Color.swimActive.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 44, height: 44)
            Image(systemName: iconForType)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.swimDeep)
        }
    }

    private var iconForType: String {
        switch goal.goalType {
        case .distanceOnly: return "arrow.right.circle"
        case .sessionsOnly: return "repeat"
        case .combo: return "scope"
        case .weeklySwims: return "calendar.badge.clock"
        }
    }

    @ViewBuilder
    private var statusBadge: some View {
        if goal.isCompleted {
            Label("Done", systemImage: "checkmark.seal.fill")
                .font(.caption.weight(.bold))
                .foregroundColor(.white)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.green.gradient)
                .clipShape(Capsule())
        } else {
            Text("\(Int(overallProgress * 100))%")
                .font(.caption.weight(.bold))
                .foregroundColor(.swimActive)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.swimActive.opacity(0.12))
                .clipShape(Capsule())
        }
    }

    private var overallProgress: Double {
        switch goal.goalType {
        case .distanceOnly: return goal.distanceProgress
        case .sessionsOnly: return goal.sessionsProgress
        case .weeklySwims: return goal.weeklyProgress
        case .combo: return (goal.distanceProgress + goal.sessionsProgress) / 2
        }
    }

    @ViewBuilder
    private var progressBlocks: some View {
        if goal.goalType == .weeklySwims {
            progressRow(
                label: "Swims this week",
                current: "\(goal.currentSessions)",
                target: "\(goal.weeklySwimTarget)",
                value: goal.weeklyProgress,
                tint: .swimActive
            )
        }
        if goal.goalType != .sessionsOnly && goal.goalType != .weeklySwims && goal.targetDistance > 0 {
            progressRow(
                label: "Distance",
                current: "\(goal.currentDistance) m",
                target: "\(goal.targetDistance) m",
                value: goal.distanceProgress,
                tint: .swimActive
            )
        }
        if goal.goalType != .distanceOnly && goal.goalType != .weeklySwims && goal.targetSessions > 0 {
            progressRow(
                label: "Sessions",
                current: "\(goal.currentSessions)",
                target: "\(goal.targetSessions)",
                value: goal.sessionsProgress,
                tint: .swimDeep
            )
        }
    }

    private func progressRow(label: String, current: String, target: String, value: Double, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.swimMuted)
                Spacer()
                Text("\(current) / \(target)")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(tint)
            }
            SwimProgressBar(value: value, tint: tint)
        }
    }
}
