//
//  OnboardingView.swift
//  169SwimSync
//

import SwiftUI

struct OnboardingView: View {
    let onComplete: () -> Void

    @State private var currentPage = 0

    private let pages = OnboardingPageData.pages

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                if currentPage < pages.count - 1 {
                    Button("Skip") {
                        completeOnboarding()
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.swimMuted)
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                }
            }
            .frame(height: 44)

            TabView(selection: $currentPage) {
                ForEach(pages) { page in
                    OnboardingPageView(page: page)
                        .tag(page.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.25), value: currentPage)

            VStack(spacing: 20) {
                pageIndicator

                Button(action: primaryAction) {
                    HStack(spacing: 8) {
                        Text(primaryButtonTitle)
                            .fontWeight(.semibold)
                        if currentPage < pages.count - 1 {
                            Image(systemName: "arrow.right")
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .foregroundColor(.white)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.swimGradientActive)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.22), Color.clear],
                                    startPoint: .top,
                                    endPoint: .center
                                )
                            )
                            .allowsHitTesting(false)
                    )
                    .compositingGroup()
                    .shadow(color: Color.swimActive.opacity(0.28), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal, 24)
            }
            .padding(.bottom, 36)
            .padding(.top, 8)
        }
        .swimScreen()
    }

    private var pageIndicator: some View {
        HStack(spacing: 8) {
            ForEach(pages) { page in
                Capsule()
                    .fill(page.id == currentPage ? Color.swimActive : Color.swimActive.opacity(0.25))
                    .frame(width: page.id == currentPage ? 24 : 8, height: 8)
                    .animation(.easeInOut(duration: 0.2), value: currentPage)
            }
        }
    }

    private var primaryButtonTitle: String {
        currentPage == pages.count - 1 ? "Get started" : "Continue"
    }

    private func primaryAction() {
        if currentPage < pages.count - 1 {
            withAnimation(.easeInOut(duration: 0.25)) {
                currentPage += 1
            }
        } else {
            completeOnboarding()
        }
    }

    private func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: AppSettingsKeys.hasCompletedOnboarding)
        onComplete()
    }
}

#Preview {
    OnboardingView(onComplete: {})
}
