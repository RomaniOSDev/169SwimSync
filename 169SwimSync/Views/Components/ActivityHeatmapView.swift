//
//  ActivityHeatmapView.swift
//  169SwimSync
//

import SwiftUI

struct ActivityHeatmapView: View {
    let days: [SwimSyncViewModel.DayActivity]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 4), count: 12)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 4) {
            ForEach(days) { day in
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(color(for: day.level))
                    .frame(height: 16)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .stroke(Color.swimBorder.opacity(day.level == 0 ? 0.5 : 0), lineWidth: 0.5)
                    )
            }
        }
    }

    private func color(for level: Int) -> Color {
        switch level {
        case 0: return Color.swimActive.opacity(0.1)
        case 1: return Color.swimActive.opacity(0.32)
        case 2: return Color.swimActive.opacity(0.52)
        case 3: return Color.swimActive.opacity(0.76)
        default: return Color.swimActive
        }
    }
}
