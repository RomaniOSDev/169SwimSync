//
//  SessionDetailView.swift
//  169SwimSync
//

import SwiftUI

struct SessionDetailView: View {
    @ObservedObject var viewModel: SwimSyncViewModel
    let session: SwimSession
    var onEdit: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    if session.hasNewPR {
                        prBanner
                    }

                    SessionCard(session: session)

                    detailsPanel

                    if !session.segments.isEmpty {
                        setsPanel
                    }

                    if let notes = session.notes, !notes.isEmpty {
                        notesPanel(notes)
                    }
                }
                .padding()
            }
            .swimScreen()
            .navigationTitle("Workout")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Edit") {
                        onEdit()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundColor(.swimActive)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .fontWeight(.semibold)
                        .foregroundColor(.swimDeep)
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }

    private var prBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "trophy.fill")
                .font(.title2)
            VStack(alignment: .leading, spacing: 2) {
                Text("New personal record!")
                    .font(.headline.weight(.bold))
                Text(session.newPRDistances.map { "\($0)m" }.joined(separator: ", "))
                    .font(.caption)
            }
            Spacer()
        }
        .foregroundColor(.white)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.swimGradientActive)
        )
        .compositingGroup()
        .shadow(color: Color.swimActive.opacity(0.25), radius: 8, x: 0, y: 4)
    }

    private var detailsPanel: some View {
        VStack(spacing: 0) {
            detailRow(icon: "drop", title: "Pool", value: session.poolLength.rawValue)
            Divider().padding(.leading, 44)
            detailRow(icon: "repeat", title: "Laps", value: "\(session.laps)")
            Divider().padding(.leading, 44)
            detailRow(icon: "speedometer", title: "Pace", value: session.formattedPace)
            Divider().padding(.leading, 44)
            detailRow(icon: "hare", title: "Speed", value: String(format: "%.1f km/h", session.speed))
            if let rpe = session.rpe {
                Divider().padding(.leading, 44)
                detailRow(icon: "bolt.fill", title: "RPE", value: "\(rpe) / 10")
            }
            Divider().padding(.leading, 44)
            detailRow(icon: "chart.pie", title: "Zone", value: session.trainingZone.rawValue)

            if !session.tags.isEmpty {
                Divider().padding(.leading, 44)
                HStack {
                    Image(systemName: "number")
                        .foregroundColor(.swimActive)
                        .frame(width: 28)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(session.tags, id: \.self) { tag in
                                Text("#\(tag)")
                                    .font(.caption.weight(.semibold))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Color.swimActive.opacity(0.12))
                                    .foregroundColor(.swimActive)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .padding(.vertical, 12)
                .padding(.horizontal, 14)
            }
        }
        .swimCard(padding: 0)
    }

    private var setsPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            SwimSectionHeader(title: "Sets", subtitle: "\(session.segments.count) intervals")
            ForEach(Array(session.segments.enumerated()), id: \.element.id) { index, seg in
                HStack {
                    Text("#\(index + 1)")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.white)
                        .frame(width: 28, height: 28)
                        .background(Color.swimActive)
                        .clipShape(Circle())
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(seg.distance) m in \(formatSec(seg.duration))")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.swimDeep)
                        if seg.restSeconds > 0 {
                            Text("Rest \(seg.restSeconds)s")
                                .font(.caption)
                                .foregroundColor(.swimMuted)
                        }
                    }
                    Spacer()
                }
            }
        }
        .swimCard()
    }

    private func notesPanel(_ notes: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            SwimSectionHeader(title: "Notes")
            Text(notes)
                .font(.body)
                .foregroundColor(.swimDeep)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .swimCard()
    }

    private func detailRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body.weight(.semibold))
                .foregroundColor(.swimActive)
                .frame(width: 28)
            Text(title)
                .font(.subheadline)
                .foregroundColor(.swimMuted)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.swimDeep)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
    }

    private func formatSec(_ s: Int) -> String {
        String(format: "%d:%02d", s / 60, s % 60)
    }
}
