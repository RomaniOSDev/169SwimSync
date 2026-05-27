//
//  OnboardingPageView.swift
//  169SwimSync
//

import SwiftUI

struct OnboardingPageView: View {
    let page: OnboardingPageData

    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                Image(page.imageName)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 280)
                    .clipped()

                LinearGradient(
                    colors: [
                        Color.swimDeep.opacity(0.85),
                        Color.swimDeep.opacity(0.4),
                        Color.clear
                    ],
                    startPoint: .bottom,
                    endPoint: .top
                )

                HStack(spacing: 10) {
                    SwimIconBadge(icon: page.icon, size: 40)
                    Text(page.title)
                        .font(.title2.weight(.bold))
                        .foregroundColor(.white)
                }
                .padding(20)
            }
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [Color.white.opacity(0.4), Color.white.opacity(0.05)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .compositingGroup()
            .shadow(color: Color.swimDeep.opacity(0.12), radius: 12, x: 0, y: 6)
            .padding(.horizontal, 20)
            .padding(.top, 16)

            VStack(alignment: .leading, spacing: 14) {
                Text(page.subtitle)
                    .font(.body)
                    .foregroundColor(.swimDeep)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(4)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 28)
            .padding(.top, 28)
            .padding(.bottom, 8)

            Spacer(minLength: 0)
        }
    }
}
