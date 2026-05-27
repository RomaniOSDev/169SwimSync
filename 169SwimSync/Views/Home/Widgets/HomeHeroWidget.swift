//
//  HomeHeroWidget.swift
//  169SwimSync
//

import SwiftUI

struct HomeHeroWidget: View {
    let totalDistance: Int
    let totalSessions: Int
    let weeklyProgress: Double
    let onSettings: () -> Void

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image(HomeImage.hero)
                .resizable()
                .scaledToFill()
                .frame(height: 200)
                .clipped()

            LinearGradient(
                colors: [
                    Color.swimDeep.opacity(0.75),
                    Color.swimDeep.opacity(0.35),
                    Color.clear
                ],
                startPoint: .bottom,
                endPoint: .top
            )

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(greeting)
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.white.opacity(0.85))
                        Text(formattedDashboardDate(Date()))
                            .font(.title2.weight(.bold))
                            .foregroundColor(.white)
                    }
                    Spacer()
                    Button(action: onSettings) {
                        Image(systemName: "gearshape.fill")
                            .font(.body.weight(.semibold))
                            .foregroundColor(.white)
                            .padding(10)
                            .background(.white.opacity(0.2))
                            .clipShape(Circle())
                    }
                }

                HStack(spacing: 10) {
                    heroChip(icon: "drop.fill", value: formatDistance(totalDistance), label: "Total")
                    heroChip(icon: "figure.pool.swim", value: "\(totalSessions)", label: "Sessions")
                    heroChip(icon: "chart.line.uptrend.xyaxis", value: "\(Int(weeklyProgress * 100))%", label: "Week")
                }
            }
            .padding(16)
        }
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.5), Color.white.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .compositingGroup()
        .shadow(color: Color.swimDeep.opacity(0.14), radius: 12, x: 0, y: 6)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Good night"
        }
    }

    private func heroChip(icon: String, value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                Text(value)
                    .font(.subheadline.weight(.bold))
            }
            Text(label)
                .font(.caption2)
                .opacity(0.85)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(.white.opacity(0.18))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    private func formatDistance(_ m: Int) -> String {
        if m >= 1000 { return String(format: "%.1fk m", Double(m) / 1000) }
        return "\(m) m"
    }
}
