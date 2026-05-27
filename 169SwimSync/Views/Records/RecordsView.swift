//
//  RecordsView.swift
//  169SwimSync
//

import SwiftUI

struct RecordsView: View {
    @ObservedObject var viewModel: SwimSyncViewModel
    @State private var showAddRecordSheet = false
    @State private var expandedRecordId: UUID?

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    SwimScreenHeader(
                        imageName: HomeImage.hero,
                        title: "Personal Records",
                        subtitle: "Your best times by stroke"
                    )
                    .padding(.horizontal)

                    RecordFilterBar(viewModel: viewModel)
                        .padding(.horizontal)

                    if viewModel.filteredRecords.isEmpty {
                        SwimEmptyState(
                            icon: "trophy",
                            title: "No records yet",
                            message: "Log workouts or add a record manually to track your bests."
                        )
                        .padding(.horizontal)
                    } else {
                        ForEach(SwimStroke.allCases, id: \.self) { stroke in
                            if let strokeRecords = viewModel.recordsByStroke[stroke], !strokeRecords.isEmpty {
                                strokeSection(stroke: stroke, records: strokeRecords)
                            }
                        }
                    }

                    SwimPrimaryButton("Add personal record", icon: "plus") {
                        showAddRecordSheet = true
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 24)
                }
                .padding(.top, 8)
            }
            .swimScreen()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
            .sheet(isPresented: $showAddRecordSheet) {
                AddRecordView(viewModel: viewModel)
            }
        }
    }

    private func strokeSection(stroke: SwimStroke, records: [PersonalRecord]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                SwimIconBadge(icon: stroke.icon, size: 36)
                Text(stroke.rawValue)
                    .font(.title3.weight(.bold))
                    .foregroundColor(.swimDeep)
                Spacer()
                Text("\(records.count)")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.swimMuted)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.swimActive.opacity(0.12))
                    .clipShape(Capsule())
            }
            .padding(.horizontal)

            ForEach(records.sorted(by: { $0.distance < $1.distance })) { record in
                VStack(spacing: 0) {
                    RecordRow(record: record, isExpanded: expandedRecordId == record.id)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3)) {
                                expandedRecordId = expandedRecordId == record.id ? nil : record.id
                            }
                        }
                    if expandedRecordId == record.id {
                        prHistoryBlock(for: record)
                            .padding(.horizontal)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }
                .padding(.horizontal)
                .contextMenu {
                    Button(role: .destructive) {
                        viewModel.deleteRecord(record)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func prHistoryBlock(for record: PersonalRecord) -> some View {
        let history = viewModel.prHistory(for: record)
        VStack(alignment: .leading, spacing: 10) {
            Text("Improvement history")
                .font(.caption.weight(.bold))
                .foregroundColor(.swimDeep)
            if history.isEmpty {
                Text("First time at this distance")
                    .font(.caption)
                    .foregroundColor(.swimMuted)
            } else {
                ForEach(history) { entry in
                    HStack {
                        Text(formattedShortDate(entry.date))
                            .font(.caption)
                            .foregroundColor(.swimMuted)
                        Spacer()
                        Text(formatTime(entry.newTime))
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.swimActive)
                        if let imp = entry.improvementSeconds, imp > 0 {
                            Text("−\(imp)s")
                                .font(.caption.weight(.bold))
                                .foregroundColor(.green)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.green.opacity(0.12))
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
        .padding(14)
        .background(Color.swimActive.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.top, -8)
    }

    private func formatTime(_ t: Int) -> String {
        String(format: "%d:%02d", t / 60, t % 60)
    }
}
