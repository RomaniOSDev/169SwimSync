//
//  HomeView.swift
//  169SwimSync
//

import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: SwimSyncViewModel
    @State private var showAddSession = false
    @State private var showTimer = false
    @State private var showTemplates = false
    @State private var showSettings = false
    @State private var showFilters = false
    @State private var selectedSession: SwimSession?
    @State private var sessionToEdit: SwimSession?
    @State private var preselectedTemplate: WorkoutTemplate?

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 18) {
                        HomeHeroWidget(
                            totalDistance: viewModel.totalDistance,
                            totalSessions: viewModel.totalSessions,
                            weeklyProgress: viewModel.weeklyProgress,
                            onSettings: { showSettings = true }
                        )
                        .padding(.horizontal)

                        HomeQuickActionsWidget(
                            onLogSwim: { showAddSession = true },
                            onTimer: { showTimer = true },
                            onTemplates: { showTemplates = true }
                        )
                        .padding(.horizontal)

                        HomeStatGridWidget(
                            totalDistance: viewModel.totalDistance,
                            totalSessions: viewModel.totalSessions,
                            totalHours: viewModel.totalHours,
                            averagePace: viewModel.averagePaceFormatted
                        )
                        .padding(.horizontal)

                        HStack(spacing: 12) {
                            HomeStreakWidget(streak: viewModel.currentStreak)
                        }
                        .padding(.horizontal)

                        HomeWeeklyWidget(
                            current: viewModel.weeklyDistance,
                            goal: viewModel.weeklyGoal,
                            progress: viewModel.weeklyProgress
                        )
                        .padding(.horizontal)

                        HomeActivityWidget(
                            days: viewModel.activityHeatmap,
                            weeklyDistance: viewModel.weeklyDistance
                        )
                        .padding(.horizontal)

                        HomeAchievementsWidget(achievements: viewModel.achievements)
                            .padding(.horizontal)

                        HomeWorkoutsWidget(
                            viewModel: viewModel,
                            showFilters: $showFilters,
                            onLogSwim: { showAddSession = true },
                            onSelect: { selectedSession = $0 },
                            onEdit: { sessionToEdit = $0 }
                        )
                        .padding(.horizontal)
                    }
                    .padding(.top, 8)
                    .padding(.bottom, 100)
                }
                .swimScreen()

                SwimFloatingBar(onTimer: { showTimer = true }, onAdd: { showAddSession = true })
                    .padding(.bottom, 8)
            }
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAddSession, onDismiss: { preselectedTemplate = nil }) {
                SessionFormView(
                    viewModel: viewModel,
                    mode: .add(template: preselectedTemplate)
                )
            }
            .sheet(isPresented: $showTimer) {
                PoolTimerView(viewModel: viewModel)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(viewModel: viewModel, showsCloseButton: true)
            }
            .sheet(isPresented: $showTemplates) {
                HomeTemplatesSheet(
                    onSelect: { template in
                        preselectedTemplate = template
                        showTemplates = false
                        showAddSession = true
                    }
                )
            }
            .sheet(item: $selectedSession) { session in
                SessionDetailView(viewModel: viewModel, session: session, onEdit: {
                    sessionToEdit = session
                    selectedSession = nil
                })
            }
            .sheet(item: $sessionToEdit) { session in
                SessionFormView(viewModel: viewModel, mode: .edit(session))
            }
        }
    }
}

// MARK: - Templates sheet

struct HomeTemplatesSheet: View {
    let onSelect: (WorkoutTemplate) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 14) {
                    ZStack(alignment: .bottomLeading) {
                        Image(HomeImage.hero)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 120)
                            .clipped()
                        LinearGradient(
                            colors: [Color.swimDeep.opacity(0.7), .clear],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                        Text("Pick a template")
                            .font(.title2.weight(.bold))
                            .foregroundColor(.white)
                            .padding()
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .padding(.horizontal)

                    ForEach(WorkoutTemplate.builtIn) { template in
                        Button {
                            onSelect(template)
                            dismiss()
                        } label: {
                            HStack(spacing: 14) {
                                Image(HomeImage.swimmer)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 56, height: 56)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(template.name)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundColor(.swimDeep)
                                    Text("\(template.distance) m · \(formatDuration(template.duration))")
                                        .font(.caption)
                                        .foregroundColor(.swimMuted)
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .foregroundColor(.swimMuted)
                            }
                            .padding(14)
                            .swimListRow(padding: 14, radius: 14)
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .swimScreen()
            .navigationTitle("Templates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundColor(.swimActive)
                }
            }
        }
    }

    private func formatDuration(_ sec: Int) -> String {
        String(format: "%d:%02d", sec / 60, sec % 60)
    }
}
