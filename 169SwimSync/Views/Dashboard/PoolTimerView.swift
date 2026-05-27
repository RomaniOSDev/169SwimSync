//
//  PoolTimerView.swift
//  169SwimSync
//

import SwiftUI

struct PoolTimerView: View {
    @ObservedObject var viewModel: SwimSyncViewModel
    @StateObject private var timerVM = PoolTimerViewModel()
    @Environment(\.dismiss) private var dismiss
    @State private var showSaveSession = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Mode", selection: $timerVM.mode) {
                    ForEach(PoolTimerMode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .padding()

                ZStack {
                    Circle()
                        .stroke(Color.swimActive.opacity(0.15), lineWidth: 12)
                        .frame(width: 220, height: 220)
                    Circle()
                        .trim(from: 0, to: timerVM.isRunning ? 0.75 : 0)
                        .stroke(Color.swimGradientActive, style: StrokeStyle(lineWidth: 12, lineCap: .round))
                        .frame(width: 220, height: 220)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1), value: timerVM.elapsedSeconds)

                    VStack(spacing: 8) {
                        Text(phaseLabel.uppercased())
                            .font(.caption.weight(.bold))
                            .foregroundColor(.swimMuted)
                        Text(timerVM.formattedElapsed)
                            .font(.system(size: 48, weight: .bold, design: .rounded))
                            .foregroundColor(.swimDeep)
                            .monospacedDigit()
                        if timerVM.mode == .intervals && timerVM.isRunning {
                            Text(timerVM.formattedPhaseRemaining)
                                .font(.title3.weight(.semibold))
                                .foregroundColor(.swimActive)
                        }
                    }
                }
                .padding(.vertical, 24)

                if timerVM.mode == .intervals {
                    intervalSettings
                }

                if timerVM.mode == .stopwatch && !timerVM.lapTimes.isEmpty {
                    lapsList
                }

                Spacer()

                controlButtons
                    .padding(.horizontal)

                if timerVM.phase == .finished {
                    SwimPrimaryButton("Save as workout", icon: "checkmark") {
                        showSaveSession = true
                    }
                    .padding()
                }
            }
            .swimScreen()
            .navigationTitle("Pool Timer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundColor(.swimActive)
                }
            }
            .sheet(isPresented: $showSaveSession) {
                SessionFormView(viewModel: viewModel, mode: .add(prefillDuration: timerVM.elapsedSeconds))
            }
            .onDisappear { timerVM.reset() }
        }
    }

    private var intervalSettings: some View {
        VStack(spacing: 10) {
            Text("Rep \(timerVM.currentRep) of \(timerVM.totalRepsSetting)")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.swimDeep)
            HStack(spacing: 12) {
                intervalStepper(label: "Swim", value: $timerVM.swimSecondsSetting, range: 10...600)
                intervalStepper(label: "Rest", value: $timerVM.restSecondsSetting, range: 5...300)
                intervalStepper(label: "Reps", value: $timerVM.totalRepsSetting, range: 1...50)
            }
        }
        .padding(.horizontal)
        .disabled(timerVM.isRunning)
    }

    private func intervalStepper(label: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.caption2.weight(.semibold))
                .foregroundColor(.swimMuted)
            Stepper("\(value.wrappedValue)", value: value, in: range)
                .labelsHidden()
            Text("\(value.wrappedValue)s")
                .font(.caption.weight(.bold))
                .foregroundColor(.swimDeep)
        }
        .frame(maxWidth: .infinity)
        .padding(10)
        .swimCard(padding: 10, radius: 12)
    }

    private var lapsList: some View {
        VStack(alignment: .leading, spacing: 8) {
            SwimSectionHeader(title: "Laps")
            ScrollView {
                ForEach(Array(timerVM.lapTimes.enumerated()), id: \.offset) { i, t in
                    HStack {
                        Text("Lap \(i + 1)")
                            .foregroundColor(.swimMuted)
                        Spacer()
                        Text(formatSec(t))
                            .fontWeight(.semibold)
                            .foregroundColor(.swimDeep)
                    }
                    .font(.caption)
                }
            }
            .frame(maxHeight: 100)
        }
        .padding(.horizontal)
    }

    private var phaseLabel: String {
        switch timerVM.phase {
        case .swimming: return timerVM.mode == .intervals ? "Swim" : "Active"
        case .resting: return "Rest"
        case .finished: return "Done"
        default: return "Ready"
        }
    }

    private var controlButtons: some View {
        HStack(spacing: 12) {
            if timerVM.phase == .idle || timerVM.phase == .finished {
                SwimPrimaryButton("Start", icon: "play.fill") { timerVM.start() }
            } else {
                Button(timerVM.isRunning ? "Pause" : "Resume") {
                    timerVM.isRunning ? timerVM.pause() : timerVM.resume()
                }
                .buttonStyle(TimerButtonStyle(color: .swimDeep))

                if timerVM.mode == .stopwatch {
                    Button("Lap") { timerVM.lap() }
                        .buttonStyle(TimerButtonStyle(color: .swimActive))
                }

                Button("Stop") { timerVM.stopAndFinish() }
                    .buttonStyle(TimerButtonStyle(color: .orange))

                Button("Reset") { timerVM.reset() }
                    .buttonStyle(TimerButtonStyle(color: .swimMuted))
            }
        }
    }

    private func formatSec(_ s: Int) -> String {
        String(format: "%02d:%02d", s / 60, s % 60)
    }
}

struct TimerButtonStyle: ButtonStyle {
    let color: Color
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.semibold))
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(color)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}
