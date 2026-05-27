//
//  OnboardingPageData.swift
//  169SwimSync
//

import Foundation

struct OnboardingPageData: Identifiable {
    let id: Int
    let imageName: String
    let title: String
    let subtitle: String
    let icon: String

    static let pages: [OnboardingPageData] = [
        OnboardingPageData(
            id: 0,
            imageName: HomeImage.swimmer,
            title: "Log every swim",
            subtitle: "Record distance, stroke, pace, and how you felt — all entered by you, no sync required.",
            icon: "figure.pool.swim"
        ),
        OnboardingPageData(
            id: 1,
            imageName: HomeImage.hero,
            title: "Set goals & PRs",
            subtitle: "Weekly targets, personal records, and achievements keep you motivated lap after lap.",
            icon: "trophy.fill"
        ),
        OnboardingPageData(
            id: 2,
            imageName: HomeImage.timer,
            title: "See your progress",
            subtitle: "Stats, activity heatmaps, streaks, and training zones show how far you've come.",
            icon: "chart.bar.fill"
        )
    ]
}
