//
//  RecordRow.swift
//  169SwimSync
//

import SwiftUI

struct RecordRow: View {
    let record: PersonalRecord
    var isExpanded: Bool = false

    var body: some View {
        HStack(spacing: 16) {
            distanceBadge
            VStack(alignment: .leading, spacing: 6) {
                Text(record.stroke.rawValue)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.swimDeep)
                Text(formattedShortDate(record.date))
                    .font(.caption)
                    .foregroundColor(.swimMuted)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(record.formattedTime)
                    .font(.title2.weight(.bold))
                    .foregroundColor(.swimActive)
                    .monospacedDigit()
                HStack(spacing: 4) {
                    Image(systemName: "trophy.fill")
                        .font(.caption2)
                    Text("Personal best")
                        .font(.caption2.weight(.medium))
                }
                .foregroundColor(.swimMuted)
            }
            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                .font(.caption.weight(.semibold))
                .foregroundColor(.swimMuted)
        }
        .swimListRow(accent: .swimActive)
    }

    private var distanceBadge: some View {
        VStack(spacing: 2) {
            Text("\(record.distance)")
                .font(.title3.weight(.bold))
                .foregroundColor(.white)
            Text("m")
                .font(.caption2.weight(.bold))
                .foregroundColor(.white.opacity(0.85))
        }
        .frame(width: 56, height: 56)
        .background(Color.swimGradientDeep)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
