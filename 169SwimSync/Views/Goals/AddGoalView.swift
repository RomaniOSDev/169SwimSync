//
//  AddGoalView.swift
//  169SwimSync
//

import SwiftUI

struct AddGoalView: View {
    @ObservedObject var viewModel: SwimSyncViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var goalType: SwimGoalType = .combo
    @State private var targetDistance: Int = 5000
    @State private var targetSessions: Int = 8
    @State private var weeklySwimTarget: Int = 3
    @State private var hasDeadline = false
    @State private var deadline = Date().addingTimeInterval(86400 * 30)

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Goal title", text: $title)

                    Picker("Goal type", selection: $goalType) {
                        ForEach(SwimGoalType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .accentColor(.swimActive)

                    Text(goalType.description)
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Section("Targets") {
                    if goalType != .sessionsOnly && goalType != .weeklySwims {
                        HStack {
                            Text("Target distance (m)")
                            Spacer()
                            TextField("", value: $targetDistance, format: .number)
                                .keyboardType(.numberPad)
                                .frame(width: 80)
                                .multilineTextAlignment(.trailing)
                        }
                    }

                    if goalType != .distanceOnly && goalType != .weeklySwims {
                        HStack {
                            Text("Target sessions")
                            Spacer()
                            TextField("", value: $targetSessions, format: .number)
                                .keyboardType(.numberPad)
                                .frame(width: 80)
                                .multilineTextAlignment(.trailing)
                        }
                    }

                    if goalType == .weeklySwims {
                        Stepper("Swims per week: \(weeklySwimTarget)", value: $weeklySwimTarget, in: 1...14)
                    }
                }

                Section {
                    Toggle("Set deadline", isOn: $hasDeadline)
                        .tint(.swimActive)
                    if hasDeadline {
                        DatePicker("Deadline", selection: $deadline, displayedComponents: .date)
                            .accentColor(.swimActive)
                    }
                }
            }
            .foregroundColor(.swimDeep)
            .scrollContentBackground(.hidden)
            .swimScreen()
            .navigationTitle("New Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.swimActive)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveGoal() }
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.swimActive)
                        .cornerRadius(8)
                        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .toolbarBackground(Color.swimBackground, for: .navigationBar)
        }
    }

    private func saveGoal() {
        let goal = SwimGoal(
            title: title.trimmingCharacters(in: .whitespaces),
            goalType: goalType,
            targetDistance: goalType == .sessionsOnly || goalType == .weeklySwims ? 0 : max(targetDistance, 1),
            targetSessions: goalType == .distanceOnly ? 0 : max(targetSessions, 1),
            weeklySwimTarget: max(weeklySwimTarget, 1),
            deadline: hasDeadline ? deadline : nil
        )
        viewModel.addGoal(goal)
        dismiss()
    }
}
