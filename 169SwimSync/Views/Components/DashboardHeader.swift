//
//  DashboardHeader.swift
//  169SwimSync
//

import SwiftUI

struct DashboardHeader: View {
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 6) {
                Text(formattedDashboardDate(Date()))
                    .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    .foregroundColor(.swimDeep)
                Text("Your swimming overview")
                    .font(.subheadline)
                    .foregroundColor(.swimMuted)
            }
            Spacer()
            ZStack {
                Circle()
                    .fill(Color.swimGradientActive)
                    .frame(width: 48, height: 48)
                Image(systemName: "figure.pool.swim")
                    .font(.title3)
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal)
    }
}

struct SwimFloatingBar: View {
    let onTimer: () -> Void
    let onAdd: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Button(action: onTimer) {
                HStack(spacing: 8) {
                    Image(systemName: "timer")
                    Text("Timer")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(
                    Capsule(style: .continuous)
                        .fill(Color.swimGradientDeep)
                )
                .compositingGroup()
                .shadow(color: Color.swimDeep.opacity(0.3), radius: 6, x: 0, y: 3)
            }

            Button(action: onAdd) {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                    Text("Log swim")
                        .font(.subheadline.weight(.bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
                .background(
                    Capsule(style: .continuous)
                        .fill(Color.swimGradientActive)
                )
                .compositingGroup()
                .shadow(color: Color.swimActive.opacity(0.32), radius: 6, x: 0, y: 3)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .swimGlassCapsule()
    }
}
