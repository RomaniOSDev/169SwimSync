//
//  AddRecordView.swift
//  169SwimSync
//

import SwiftUI

struct AddRecordView: View {
    @ObservedObject var viewModel: SwimSyncViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var stroke: SwimStroke = .freestyle
    @State private var distance: Int = 100
    @State private var minutes: Int = 1
    @State private var seconds: Int = 30
    @State private var date = Date()

    private let recordDistances = [50, 100, 200, 400, 800, 1500]

    var body: some View {
        NavigationStack {
            Form {
                Picker("Stroke", selection: $stroke) {
                    ForEach(SwimStroke.allCases, id: \.self) { stroke in
                        Label(stroke.rawValue, systemImage: stroke.icon).tag(stroke)
                    }
                }
                .accentColor(.swimActive)

                Picker("Distance", selection: $distance) {
                    ForEach(recordDistances, id: \.self) { value in
                        Text("\(value) m").tag(value)
                    }
                }
                .accentColor(.swimActive)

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

                DatePicker("Date", selection: $date, displayedComponents: .date)
                    .accentColor(.swimActive)
            }
            .foregroundColor(.swimDeep)
            .scrollContentBackground(.hidden)
            .swimScreen()
            .navigationTitle("Add Record")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.swimActive)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveRecord()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.swimActive)
                    .cornerRadius(8)
                }
            }
            .toolbarBackground(Color.swimBackground, for: .navigationBar)
        }
    }

    private func saveRecord() {
        let time = max(minutes, 0) * 60 + max(min(seconds, 59), 0)
        let record = PersonalRecord(
            id: UUID(),
            stroke: stroke,
            distance: distance,
            time: time,
            date: date
        )
        viewModel.addRecord(record)
        dismiss()
    }
}
