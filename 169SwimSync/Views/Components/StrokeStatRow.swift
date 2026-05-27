//
//  StrokeStatRow.swift
//  169SwimSync
//

import SwiftUI

struct StrokeStatRow: View {
    let name: String
    let icon: String
    let distance: Int
    let maxDistance: Int

    private var fraction: Double {
        guard maxDistance > 0 else { return 0 }
        return Double(distance) / Double(maxDistance)
    }

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.swimActive)
                    .frame(width: 24)
                Text(name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.swimDeep)
                Spacer()
                Text("\(distance) m")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.swimActive)
            }
            SwimProgressBar(value: fraction, tint: .swimActive, height: 6)
        }
    }
}
