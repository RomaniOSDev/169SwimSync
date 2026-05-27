//
//  SwimScreenHeader.swift
//  169SwimSync
//

import SwiftUI

/// Compact illustrated header for secondary tabs — one shadow, static image.
struct SwimScreenHeader: View {
    let imageName: String
    let title: String
    var subtitle: String?

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image(imageName)
                .resizable()
                .scaledToFill()
                .frame(height: 96)
                .clipped()

            LinearGradient(
                colors: [Color.swimDeep.opacity(0.8), Color.swimDeep.opacity(0.25), .clear],
                startPoint: .bottom,
                endPoint: .top
            )

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.title2.weight(.bold))
                    .foregroundColor(.white)
                if let subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.85))
                }
            }
            .padding(14)
        }
        .frame(height: 96)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
        .compositingGroup()
        .shadow(color: Color.swimDeep.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}
