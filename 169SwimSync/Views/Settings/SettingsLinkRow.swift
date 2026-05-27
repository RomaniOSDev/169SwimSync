//
//  SettingsLinkRow.swift
//  169SwimSync
//

import SwiftUI

struct SettingsLinkRow: View {
    let title: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.body.weight(.semibold))
                    .foregroundColor(.swimActive)
                    .frame(width: 32, height: 32)
                    .background(Color.swimActive.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                Text(title)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.swimDeep)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.swimMuted)
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }
}
