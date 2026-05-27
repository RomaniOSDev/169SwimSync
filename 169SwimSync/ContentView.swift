//
//  ContentView.swift
//  169SwimSync
//

import SwiftUI

struct ContentView: View {
    @AppStorage(AppSettingsKeys.hasCompletedOnboarding) private var hasCompletedOnboarding = false
    @StateObject private var viewModel = SwimSyncViewModel()
    @State private var selectedTab = 0

    init() {
        SwimTabBarStyle.apply()
        SwimNavBarStyle.apply()
    }

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                mainTabView
            } else {
                OnboardingView {
                    hasCompletedOnboarding = true
                    viewModel.loadFromUserDefaults()
                }
            }
        }
        .onAppear {
            if hasCompletedOnboarding {
                viewModel.loadFromUserDefaults()
            }
        }
    }

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            RecordsView(viewModel: viewModel)
                .tabItem {
                    Label("Records", systemImage: "trophy.fill")
                }
                .tag(1)

            StatsView(viewModel: viewModel)
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
                .tag(2)

            GoalsView(viewModel: viewModel)
                .tabItem {
                    Label("Goals", systemImage: "target")
                }
                .tag(3)

            SettingsView(viewModel: viewModel)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .tint(.swimActive)
    }
}

#Preview {
    ContentView()
}

#Preview("Onboarding") {
    OnboardingView(onComplete: {})
}
