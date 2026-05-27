//
//  HomeStatGridWidget.swift
//  169SwimSync
//

import SwiftUI

struct HomeStatGridWidget: View {
    let totalDistance: Int
    let totalSessions: Int
    let totalHours: Int
    let averagePace: String

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            HomeMiniStatWidget(
                title: "Distance",
                value: formatDistance(totalDistance),
                icon: "drop.fill",
                imageName: nil,
                tint: .swimActive
            )
            HomeMiniStatWidget(
                title: "Sessions",
                value: "\(totalSessions)",
                icon: "figure.pool.swim",
                imageName: HomeImage.swimmer,
                tint: .swimDeep
            )
            HomeMiniStatWidget(
                title: "Hours",
                value: "\(totalHours)",
                icon: "clock.fill",
                imageName: nil,
                tint: .swimDeep
            )
            HomeMiniStatWidget(
                title: "Avg pace",
                value: averagePace,
                icon: "speedometer",
                imageName: nil,
                tint: .swimActive
            )
        }
    }

    private func formatDistance(_ m: Int) -> String {
        if m >= 1000 { return String(format: "%.1fk", Double(m) / 1000) }
        return "\(m)"
    }
}

struct HomeMiniStatWidget: View {
    let title: String
    let value: String
    let icon: String
    let imageName: String?
    let tint: Color

    var body: some View {
        ZStack(alignment: .topTrailing) {
            if let imageName {
                Image(imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 70, height: 70)
                    .clipped()
                    .opacity(0.22)
                    .offset(x: 8, y: -8)
            }

            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .foregroundColor(tint)
                    .padding(8)
                    .background(tint.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(value)
                        .font(.title3.weight(.bold))
                        .foregroundColor(.swimDeep)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                    Text(title)
                        .font(.caption.weight(.medium))
                        .foregroundColor(.swimMuted)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .swimCard(padding: 14, radius: 16)
    }
}
