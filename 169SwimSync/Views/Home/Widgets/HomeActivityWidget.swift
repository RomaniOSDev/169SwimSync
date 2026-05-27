//
//  HomeActivityWidget.swift
//  169SwimSync
//

import SwiftUI

struct HomeActivityWidget: View {
    let days: [SwimSyncViewModel.DayActivity]
    let weeklyDistance: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Activity")
                        .font(.headline.weight(.semibold))
                        .foregroundColor(.swimDeep)
                    Text("Last 12 weeks")
                        .font(.caption)
                        .foregroundColor(.swimMuted)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(weeklyDistance) m")
                        .font(.title3.weight(.bold))
                        .foregroundColor(.swimActive)
                    Text("this week")
                        .font(.caption2)
                        .foregroundColor(.swimMuted)
                }
            }

            ActivityHeatmapView(days: days)

            HStack(spacing: 6) {
                Text("Less")
                    .font(.caption2)
                    .foregroundColor(.swimMuted)
                ForEach(0..<5, id: \.self) { level in
                    RoundedRectangle(cornerRadius: 3)
                        .fill(heatColor(level))
                        .frame(width: 12, height: 12)
                }
                Text("More")
                    .font(.caption2)
                    .foregroundColor(.swimMuted)
            }
        }
        .swimCard(padding: 16, radius: 18)
    }

    private func heatColor(_ level: Int) -> Color {
        switch level {
        case 0: return Color.swimActive.opacity(0.12)
        case 1: return Color.swimActive.opacity(0.35)
        case 2: return Color.swimActive.opacity(0.55)
        case 3: return Color.swimActive.opacity(0.78)
        default: return Color.swimActive
        }
    }
}
