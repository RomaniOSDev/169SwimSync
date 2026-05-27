//
//  SessionCard.swift
//  169SwimSync
//

import SwiftUI

struct SessionCard: View {
    let session: SwimSession

    private var accentColor: Color { .swimActive }

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            SwimIconBadge(icon: session.stroke.icon, size: 52, gradient: strokeGradient)

            VStack(alignment: .leading, spacing: 10) {
                headerRow
                metricsRow
                footerRow
            }
        }
        .swimListRow(accent: accentColor)
    }

    private var strokeGradient: LinearGradient {
        LinearGradient(
            colors: [Color.swimActive, Color.swimDeep.opacity(0.9)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var headerRow: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(session.stroke.rawValue)
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.swimDeep)
                    if session.hasNewPR {
                        prBadge
                    }
                    if session.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
                Text(formattedDate(session.date))
                    .font(.caption)
                    .foregroundColor(.swimMuted)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(session.distance)")
                    .font(.title2.weight(.bold))
                    .foregroundColor(.swimActive)
                Text("meters")
                    .font(.caption2.weight(.medium))
                    .foregroundColor(.swimMuted)
            }
        }
    }

    private var prBadge: some View {
        Text("PR")
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(Color.swimGradientActive)
            .foregroundColor(.white)
            .clipShape(Capsule())
    }

    private var metricsRow: some View {
        HStack(spacing: 8) {
            SwimMetricPill(icon: "clock", text: session.formattedDuration)
            SwimMetricPill(icon: "speedometer", text: session.formattedPace)
            SwimMetricPill(icon: "wave.3.right", text: "\(session.laps) laps", tint: .swimDeep)
        }
        .lineLimit(1)
    }

    private var footerRow: some View {
        VStack(alignment: .leading, spacing: 8) {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                Circle()
                    .fill(session.feeling.color)
                    .frame(width: 8, height: 8)
                Text(session.feeling.rawValue)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.swimMuted)
            }

            if let rpe = session.rpe {
                SwimMetricPill(icon: "bolt.fill", text: "RPE \(rpe)", tint: .swimDeep)
            }

            Spacer()

            if let hr = session.avgHeartRate {
                SwimMetricPill(icon: "heart.fill", text: "\(hr)", tint: .pink.opacity(0.9))
            }
            if let cal = session.calories {
                SwimMetricPill(icon: "flame.fill", text: "\(cal)", tint: .orange)
            }
        }

        if !session.tags.isEmpty {
            HStack(spacing: 6) {
                ForEach(session.tags.prefix(4), id: \.self) { tag in
                    Text("#\(tag)")
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.swimActive)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.swimActive.opacity(0.1))
                        .clipShape(Capsule())
                }
            }
        }
        }
    }
}
