//
//  TrendCell.swift
//  169SwimSync
//

import SwiftUI

struct TrendCell: View {
    let trend: SwimSyncViewModel.TrendComparison

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(trend.improved ? Color.swimActive.opacity(0.15) : Color.swimMuted.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: trend.improved ? "arrow.up.right" : "arrow.down.right")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(trend.improved ? .swimActive : .swimMuted)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(trend.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.swimDeep)
                HStack(spacing: 12) {
                    VStack(alignment: .leading) {
                        Text("This week")
                            .font(.caption2)
                            .foregroundColor(.swimMuted)
                        Text(trend.current)
                            .font(.caption.weight(.bold))
                            .foregroundColor(.swimActive)
                    }
                    VStack(alignment: .leading) {
                        Text("Last week")
                            .font(.caption2)
                            .foregroundColor(.swimMuted)
                        Text(trend.previous)
                            .font(.caption.weight(.medium))
                            .foregroundColor(.swimMuted)
                    }
                }
            }
            Spacer()
        }
        .padding(.vertical, 4)
    }
}
