//
//  SessionFormView.swift
//  169SwimSync
//

import SwiftUI

enum SessionFormMode {
    case add(prefillDuration: Int? = nil, template: WorkoutTemplate? = nil)
    case edit(SwimSession)
}

struct SessionFormView: View {
    @ObservedObject var viewModel: SwimSyncViewModel
    let mode: SessionFormMode
    @Environment(\.dismiss) private var dismiss

    @State private var stroke: SwimStroke = .freestyle
    @State private var distance: Int = 1000
    @State private var minutes: Int = 30
    @State private var seconds: Int = 0
    @State private var poolLength: PoolLength = .olympic
    @State private var customLength: Int = 25
    @State private var heartRateText = ""
    @State private var caloriesText = ""
    @State private var feeling: SwimFeeling = .good
    @State private var rpe: Double = 5
    @State private var notes = ""
    @State private var isFavorite = false
    @State private var segments: [SwimSegment] = []
    @State private var showAddSegment = false
    @State private var sessionDate = Date()
    @State private var savedWithPR = false

    private let distancePresets = [500, 1000, 1500, 2000]
    private let timePresets: [(Int, Int)] = [(20, 0), (30, 0), (45, 0), (60, 0)]

    private var isEditing: Bool {
        if case .edit = mode { return true }
        return false
    }

    private var navigationTitle: String {
        isEditing ? "Edit Workout" : "New Workout"
    }

    var body: some View {
        NavigationStack {
            Form {
                if !WorkoutTemplate.builtIn.isEmpty {
                    templatesSection
                }

                Section("Quick presets") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(distancePresets, id: \.self) { d in
                                presetButton("\(d) m") { distance = d }
                            }
                        }
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(Array(timePresets.enumerated()), id: \.offset) { _, preset in
                                presetButton("\(preset.0):\(String(format: "%02d", preset.1))") {
                                    minutes = preset.0
                                    seconds = preset.1
                                }
                            }
                        }
                    }
                }

                Section("Workout") {
                    Picker("Stroke", selection: $stroke) {
                        ForEach(SwimStroke.allCases, id: \.self) { s in
                            Label(s.rawValue, systemImage: s.icon).tag(s)
                        }
                    }
                    .accentColor(.swimActive)

                    HStack {
                        Text("Distance (m)")
                        Spacer()
                        TextField("", value: $distance, format: .number)
                            .keyboardType(.numberPad)
                            .frame(width: 80)
                            .multilineTextAlignment(.trailing)
                    }

                    HStack {
                        Text("Time")
                        Spacer()
                        TextField("MM", value: $minutes, format: .number)
                            .keyboardType(.numberPad)
                            .frame(width: 50)
                            .multilineTextAlignment(.trailing)
                        Text(":")
                        TextField("SS", value: $seconds, format: .number)
                            .keyboardType(.numberPad)
                            .frame(width: 50)
                            .multilineTextAlignment(.trailing)
                    }

                    if isEditing {
                        DatePicker("Date", selection: $sessionDate)
                            .accentColor(.swimActive)
                    }

                    Picker("Pool length", selection: $poolLength) {
                        ForEach(PoolLength.allCases, id: \.self) { length in
                            Text(length.rawValue).tag(length)
                        }
                    }
                    .accentColor(.swimActive)

                    if poolLength == .custom {
                        HStack {
                            Text("Length (m)")
                            Spacer()
                            TextField("", value: $customLength, format: .number)
                                .keyboardType(.numberPad)
                                .frame(width: 80)
                                .multilineTextAlignment(.trailing)
                        }
                    }
                }

                segmentsSection

                Section(header: Text("Physical metrics").foregroundColor(.gray)) {
                    HStack {
                        Text("Avg heart rate")
                        Spacer()
                        TextField("", text: $heartRateText)
                            .keyboardType(.numberPad)
                            .frame(width: 80)
                            .multilineTextAlignment(.trailing)
                        Text("bpm")
                    }
                    HStack {
                        Text("Calories")
                        Spacer()
                        TextField("", text: $caloriesText)
                            .keyboardType(.numberPad)
                            .frame(width: 80)
                            .multilineTextAlignment(.trailing)
                    }
                }

                Section(header: Text("Effort").foregroundColor(.gray)) {
                    Picker("Mood", selection: $feeling) {
                        ForEach(SwimFeeling.allCases, id: \.self) { f in
                            Text(f.rawValue).tag(f)
                        }
                    }
                    .accentColor(.swimActive)

                    VStack(alignment: .leading) {
                        Text("RPE: \(Int(rpe)) / 10")
                            .foregroundColor(.swimDeep)
                        Slider(value: $rpe, in: 1...10, step: 1)
                            .tint(.swimActive)
                    }

                    TextEditor(text: $notes)
                        .frame(height: 80)
                        .foregroundColor(.swimDeep)
                    Text("Use #technique #endurance tags in notes")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }

                Section {
                    Toggle("Add to favorites", isOn: $isFavorite)
                        .tint(.swimActive)
                }
            }
            .foregroundColor(.swimDeep)
            .scrollContentBackground(.hidden)
            .swimScreen()
            .navigationTitle(navigationTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.swimActive)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.swimActive)
                        .cornerRadius(8)
                }
            }
            .toolbarBackground(Color.swimBackground, for: .navigationBar)
            .onAppear(perform: loadInitialState)
            .alert("New PR!", isPresented: $savedWithPR) {
                Button("OK", role: .cancel) { dismiss() }
            } message: {
                Text("You set new personal record(s) with this workout!")
            }
        }
    }

    private var templatesSection: some View {
        Section("Templates") {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(WorkoutTemplate.builtIn) { template in
                        Button(template.name) { applyTemplate(template) }
                            .font(.caption)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.swimActive.opacity(0.15))
                            .foregroundColor(.swimActive)
                            .cornerRadius(8)
                    }
                }
            }
        }
    }

    private var segmentsSection: some View {
        Section("Sets (optional)") {
            ForEach(segments) { seg in
                HStack {
                    VStack(alignment: .leading) {
                        Text("\(seg.distance) m · \(formatSec(seg.duration))")
                        if seg.restSeconds > 0 {
                            Text("Rest \(seg.restSeconds)s").font(.caption).foregroundColor(.gray)
                        }
                    }
                    Spacer()
                    Button(role: .destructive) {
                        segments.removeAll { $0.id == seg.id }
                        syncFromSegments()
                    } label: { Image(systemName: "trash") }
                }
            }
            Button("Add set") { showAddSegment = true }
                .foregroundColor(.swimActive)
        }
        .sheet(isPresented: $showAddSegment) {
            AddSegmentSheet(stroke: stroke) { seg in
                segments.append(seg)
                syncFromSegments()
            }
        }
    }

    private func presetButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.swimActive.opacity(0.12))
                .foregroundColor(.swimActive)
                .cornerRadius(8)
        }
    }

    private func applyTemplate(_ t: WorkoutTemplate) {
        stroke = t.stroke
        distance = t.distance
        minutes = t.duration / 60
        seconds = t.duration % 60
        segments = t.segments
        rpe = Double(t.suggestedRPE)
        notes = t.suggestedNotes
        if !segments.isEmpty { syncFromSegments() }
    }

    private func syncFromSegments() {
        let t = SwimSession.totals(from: segments)
        distance = t.distance
        minutes = t.duration / 60
        seconds = t.duration % 60
    }

    private func loadInitialState() {
        poolLength = viewModel.defaultPoolLength
        switch mode {
        case .add(let prefill, let template):
            if let template {
                applyTemplate(template)
            } else if let sec = prefill, sec > 0 {
                minutes = sec / 60
                seconds = sec % 60
            }
        case .edit(let session):
            stroke = session.stroke
            distance = session.distance
            minutes = session.duration / 60
            seconds = session.duration % 60
            poolLength = session.poolLength
            customLength = session.customPoolMeters ?? 25
            heartRateText = session.avgHeartRate.map(String.init) ?? ""
            caloriesText = session.calories.map(String.init) ?? ""
            feeling = session.feeling
            rpe = Double(session.rpe ?? 5)
            notes = session.notes ?? ""
            isFavorite = session.isFavorite
            segments = session.segments
            sessionDate = session.date
        }
    }

    private func save() {
        let duration = max(minutes, 0) * 60 + max(min(seconds, 59), 0)
        let session = viewModel.buildSession(
            stroke: stroke,
            distance: distance,
            duration: duration,
            poolLength: poolLength,
            customPoolMeters: poolLength == .custom ? customLength : nil,
            avgHeartRate: Int(heartRateText),
            calories: Int(caloriesText),
            feeling: feeling,
            rpe: Int(rpe),
            notes: notes.isEmpty ? nil : notes,
            segments: segments,
            isFavorite: isFavorite,
            date: isEditing ? sessionDate : Date(),
            existingId: existingId,
            createdAt: existingCreatedAt
        )

        switch mode {
        case .add:
            let saved = viewModel.addSession(session)
            if saved.hasNewPR {
                savedWithPR = true
            } else {
                dismiss()
            }
        case .edit:
            viewModel.updateSession(session)
            dismiss()
        }
    }

    private var existingId: UUID? {
        if case .edit(let s) = mode { return s.id }
        return nil
    }

    private var existingCreatedAt: Date? {
        if case .edit(let s) = mode { return s.createdAt }
        return nil
    }

    private func formatSec(_ s: Int) -> String {
        String(format: "%d:%02d", s / 60, s % 60)
    }
}

struct AddSegmentSheet: View {
    let stroke: SwimStroke
    let onAdd: (SwimSegment) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var distance = 100
    @State private var minutes = 1
    @State private var seconds = 30
    @State private var rest = 15

    var body: some View {
        NavigationStack {
            Form {
                HStack {
                    Text("Distance (m)")
                    Spacer()
                    TextField("", value: $distance, format: .number)
                        .keyboardType(.numberPad)
                        .frame(width: 80)
                }
                HStack {
                    Text("Swim time")
                    Spacer()
                    TextField("MM", value: $minutes, format: .number).frame(width: 50)
                    Text(":")
                    TextField("SS", value: $seconds, format: .number).frame(width: 50)
                }
                HStack {
                    Text("Rest (sec)")
                    Spacer()
                    TextField("", value: $rest, format: .number)
                        .keyboardType(.numberPad)
                        .frame(width: 80)
                }
            }
            .navigationTitle("Add Set")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let dur = minutes * 60 + seconds
                        onAdd(SwimSegment(distance: distance, duration: dur, restSeconds: rest, stroke: stroke))
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}
