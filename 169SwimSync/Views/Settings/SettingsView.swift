//
//  SettingsView.swift
//  169SwimSync
//

import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: SwimSyncViewModel
    var showsCloseButton: Bool = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    SwimScreenHeader(
                        imageName: HomeImage.timer,
                        title: "Settings",
                        subtitle: "Goals, defaults & reminders"
                    )

                    settingsCard(title: "Weekly goal", icon: "flag.checkered") {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("\(viewModel.weeklyGoalMeters) meters per week")
                                .font(.title3.weight(.bold))
                                .foregroundColor(.swimDeep)
                            Slider(
                                value: Binding(
                                    get: { Double(viewModel.weeklyGoalMeters) },
                                    set: { viewModel.weeklyGoalMeters = Int($0) }
                                ),
                                in: 500...50000,
                                step: 500
                            )
                            .tint(.swimActive)
                        }
                    }

                    settingsCard(title: "Defaults", icon: "ruler") {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Default pool length")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.swimMuted)
                            HStack(spacing: 8) {
                                ForEach(PoolLength.allCases, id: \.self) { pool in
                                    SwimChipButton(
                                        title: pool.rawValue,
                                        isSelected: viewModel.defaultPoolLength == pool
                                    ) {
                                        viewModel.defaultPoolLength = pool
                                    }
                                }
                            }
                        }
                    }

                    settingsCard(title: "Reminders", icon: "bell.badge") {
                        Toggle(isOn: $viewModel.reminderEnabled) {
                            Text("Daily workout reminder")
                                .font(.subheadline.weight(.medium))
                        }
                        .tint(.swimActive)
                        .onChange(of: viewModel.reminderEnabled) { _ in
                            Task { await viewModel.applyReminderSettings() }
                        }

                        if viewModel.reminderEnabled {
                            DatePicker(
                                "Reminder time",
                                selection: reminderDateBinding,
                                displayedComponents: .hourAndMinute
                            )
                            .accentColor(.swimActive)
                        }
                    }

                    settingsCard(title: "Support & Legal", icon: "heart.text.square.fill") {
                        VStack(spacing: 4) {
                            SettingsLinkRow(
                                title: "Rate us",
                                icon: "star.fill"
                            ) {
                                AppExternalLinks.rateApp()
                            }

                            Divider().opacity(0.5)

                            SettingsLinkRow(
                                title: AppExternalLinks.privacyPolicy.title,
                                icon: AppExternalLinks.privacyPolicy.icon
                            ) {
                                AppExternalLinks.open(.privacyPolicy)
                            }

                            Divider().opacity(0.5)

                            SettingsLinkRow(
                                title: AppExternalLinks.termsOfService.title,
                                icon: AppExternalLinks.termsOfService.icon
                            ) {
                                AppExternalLinks.open(.termsOfService)
                            }
                        }
                    }

                    appVersionFooter
                }
                .padding()
            }
            .swimScreen()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if showsCloseButton {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { dismiss() }
                            .fontWeight(.semibold)
                            .foregroundColor(.swimActive)
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .onDisappear { viewModel.saveSettings() }
        }
    }

    private var appVersionFooter: some View {
        let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"

        return Text("Version \(version) (\(build))")
            .font(.caption)
            .foregroundColor(.swimMuted)
            .frame(maxWidth: .infinity)
            .padding(.top, 8)
    }

    private func settingsCard<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                SwimIconBadge(icon: icon, size: 36)
                Text(title)
                    .font(.headline.weight(.semibold))
                    .foregroundColor(.swimDeep)
            }
            content()
        }
        .swimFloatingCard()
    }

    private var reminderDateBinding: Binding<Date> {
        Binding(
            get: {
                var c = DateComponents()
                c.hour = viewModel.reminderHour
                c.minute = viewModel.reminderMinute
                return Calendar.current.date(from: c) ?? Date()
            },
            set: { date in
                let c = Calendar.current.dateComponents([.hour, .minute], from: date)
                viewModel.reminderHour = c.hour ?? 18
                viewModel.reminderMinute = c.minute ?? 0
                Task { await viewModel.applyReminderSettings() }
            }
        )
    }
}
