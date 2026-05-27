//
//  GoalsView.swift
//  169SwimSync
//

import SwiftUI

struct GoalsView: View {
    @ObservedObject var viewModel: SwimSyncViewModel
    @State private var showAddGoalSheet = false

    private var activeGoals: [SwimGoal] { viewModel.goals.filter { !$0.isCompleted } }
    private var completedGoals: [SwimGoal] { viewModel.goals.filter(\.isCompleted) }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    SwimScreenHeader(
                        imageName: HomeImage.swimmer,
                        title: "Goals",
                        subtitle: "Track distance, sessions & weekly targets"
                    )
                    .padding(.horizontal)

                    if viewModel.goals.isEmpty {
                        SwimEmptyState(
                            icon: "target",
                            title: "No goals yet",
                            message: "Set a distance, session, or weekly swim target to stay motivated."
                        )
                        .padding(.horizontal)
                        .padding(.top, 24)
                    } else {
                        if !activeGoals.isEmpty {
                            goalsSection(title: "In progress", subtitle: "\(activeGoals.count) active", goals: activeGoals)
                        }
                        if !completedGoals.isEmpty {
                            goalsSection(title: "Completed", subtitle: nil, goals: completedGoals)
                        }
                    }

                    SwimPrimaryButton("Create new goal", icon: "plus") {
                        showAddGoalSheet = true
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                }
                .padding(.top, 8)
            }
            .swimScreen()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAddGoalSheet) {
                AddGoalView(viewModel: viewModel)
            }
        }
    }

    private func goalsSection(title: String, subtitle: String?, goals: [SwimGoal]) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            SwimSectionHeader(title: title, subtitle: subtitle)
                .padding(.horizontal)

            ForEach(goals) { goal in
                GoalCard(goal: goal)
                    .padding(.horizontal)
                    .contextMenu {
                        if !goal.isCompleted {
                            Button { viewModel.completeGoal(goal) } label: {
                                Label("Mark complete", systemImage: "checkmark.seal")
                            }
                        }
                        Button(role: .destructive) {
                            viewModel.deleteGoal(goal)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
            }
        }
    }
}
