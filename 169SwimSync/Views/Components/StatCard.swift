//
//  StatCard.swift
//  169SwimSync
//

import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    var compact: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 8 : 12) {
            HStack {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [color.opacity(0.22), color.opacity(0.08)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: compact ? 36 : 40, height: compact ? 36 : 40)
                    Image(systemName: icon)
                        .font(.system(size: compact ? 14 : 16, weight: .semibold))
                        .foregroundColor(color)
                }
                Spacer(minLength: 0)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(compact ? .title3.weight(.bold) : .title2.weight(.bold))
                    .foregroundColor(.swimDeep)
                    .lineLimit(1)
                    .minimumScaleFactor(0.65)
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.swimMuted)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .swimCard(padding: compact ? 14 : 16)
    }
}
