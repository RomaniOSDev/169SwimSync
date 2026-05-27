//
//  Achievement.swift
//  169SwimSync
//

import Foundation

struct Achievement: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let description: String
    let icon: String
    var unlockedAt: Date?

    var isUnlocked: Bool { unlockedAt != nil }

    static let catalog: [Achievement] = [
        Achievement(id: "distance_10k", title: "10K Total", description: "Swim 10,000 m in total", icon: "drop.fill"),
        Achievement(id: "sessions_50", title: "50 Sessions", description: "Log 50 workouts", icon: "figure.pool.swim"),
        Achievement(id: "first_butterfly", title: "Fly Day", description: "Log a butterfly workout", icon: "wave.3.forward"),
        Achievement(id: "streak_7", title: "7-Day Streak", description: "Swim 7 days in a row", icon: "flame.fill"),
        Achievement(id: "first_pr", title: "First PR", description: "Set your first personal record", icon: "trophy.fill"),
        Achievement(id: "goal_complete", title: "Goal Crusher", description: "Complete any goal", icon: "target"),
        Achievement(id: "distance_50k", title: "50K Total", description: "Swim 50,000 m in total", icon: "medal.fill")
    ]
}
