//
//  PoolTimerViewModel.swift
//  169SwimSync
//

import Foundation
import Combine

enum PoolTimerMode: String, CaseIterable, Hashable {
    case stopwatch = "Stopwatch"
    case intervals = "Intervals"
}

enum PoolTimerPhase {
    case idle
    case swimming
    case resting
    case finished
}

@MainActor
final class PoolTimerViewModel: ObservableObject {
    @Published var mode: PoolTimerMode = .stopwatch
    @Published var phase: PoolTimerPhase = .idle
    @Published var elapsedSeconds: Int = 0
    @Published var currentRep: Int = 0
    @Published var swimSecondsSetting: Int = 60
    @Published var restSecondsSetting: Int = 20
    @Published var totalRepsSetting: Int = 10
    @Published var phaseRemaining: Int = 0
    @Published var lapTimes: [Int] = []

    private var timer: Timer?
    private var phaseStartElapsed: Int = 0

    var formattedElapsed: String { formatTime(elapsedSeconds) }
    var formattedPhaseRemaining: String { formatTime(phaseRemaining) }
    var isRunning: Bool { phase == .swimming || phase == .resting }

    func start() {
        guard phase == .idle || phase == .finished else { return }
        elapsedSeconds = 0
        currentRep = mode == .intervals ? 1 : 0
        lapTimes = []
        if mode == .intervals {
            phase = .swimming
            phaseRemaining = swimSecondsSetting
            phaseStartElapsed = 0
        } else {
            phase = .swimming
            phaseRemaining = 0
        }
        startTimer()
    }

    func pause() {
        timer?.invalidate()
        timer = nil
    }

    func resume() {
        guard phase == .swimming || phase == .resting else { return }
        startTimer()
    }

    func reset() {
        timer?.invalidate()
        timer = nil
        phase = .idle
        elapsedSeconds = 0
        currentRep = 0
        phaseRemaining = 0
        lapTimes = []
    }

    func lap() {
        guard mode == .stopwatch, phase == .swimming else { return }
        lapTimes.append(elapsedSeconds)
    }

    func stopAndFinish() {
        timer?.invalidate()
        timer = nil
        phase = .finished
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
    }

    private func tick() {
        elapsedSeconds += 1
        guard mode == .intervals else { return }

        phaseRemaining = max(phaseRemaining - 1, 0)
        if phaseRemaining > 0 { return }

        switch phase {
        case .swimming:
            if currentRep >= totalRepsSetting {
                stopAndFinish()
            } else {
                phase = .resting
                phaseRemaining = restSecondsSetting
            }
        case .resting:
            currentRep += 1
            phase = .swimming
            phaseRemaining = swimSecondsSetting
        default:
            break
        }
    }

    private func formatTime(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}
