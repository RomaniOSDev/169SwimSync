//
//  HomeWorkoutsWidget.swift
//  169SwimSync
//

import SwiftUI

struct HomeWorkoutsWidget: View {
    @ObservedObject var viewModel: SwimSyncViewModel
    @Binding var showFilters: Bool
    var onLogSwim: () -> Void = {}
    let onSelect: (SwimSession) -> Void
    let onEdit: (SwimSession) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            SwimSectionHeader(
                title: "Recent workouts",
                subtitle: "\(viewModel.filteredSessions.count) sessions",
                actionTitle: "Filters",
                action: { withAnimation(.spring(response: 0.35)) { showFilters.toggle() } }
            )

            SessionFilterSortBar(viewModel: viewModel, showFilters: $showFilters)

            if viewModel.filteredSessions.isEmpty {
                HomeEmptyWorkoutsCard(onLog: onLogSwim)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(viewModel.filteredSessions.prefix(8)) { session in
                        HomeWorkoutRow(session: session)
                            .onTapGesture { onSelect(session) }
                            .contextMenu {
                                Button { viewModel.toggleFavorite(session) } label: {
                                    Label("Favorite", systemImage: "star")
                                }
                                Button { onEdit(session) } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                Button(role: .destructive) {
                                    viewModel.deleteSession(session)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }

                if viewModel.filteredSessions.count > 8 {
                    Text("+ \(viewModel.filteredSessions.count - 8) more — use filters to narrow")
                        .font(.caption)
                        .foregroundColor(.swimMuted)
                        .frame(maxWidth: .infinity)
                }
            }
        }
    }
}

struct HomeWorkoutRow: View {
    let session: SwimSession

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                Image(HomeImage.swimmer)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 56, height: 56)
                    .clipped()
                    .opacity(0.35)

                Image(systemName: session.stroke.icon)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.white)
            }
            .frame(width: 56, height: 56)
            .background(Color.swimGradientActive)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(session.stroke.rawValue)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.swimDeep)
                    if session.hasNewPR {
                        Text("PR")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.orange)
                            .clipShape(Capsule())
                    }
                    if session.isFavorite {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundColor(.orange)
                    }
                }
                Text(shortDate(session.date))
                    .font(.caption)
                    .foregroundColor(.swimMuted)

                HStack(spacing: 8) {
                    SwimMetricPill(icon: "clock", text: session.formattedDuration, tint: .swimDeep)
                    SwimMetricPill(icon: "speedometer", text: session.formattedPace)
                }
            }

            Spacer(minLength: 0)

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(session.distance)")
                    .font(.title3.weight(.bold))
                    .foregroundColor(.swimActive)
                Text("m")
                    .font(.caption2)
                    .foregroundColor(.swimMuted)
            }

            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundColor(.swimMuted)
        }
        .swimListRow(padding: 12, radius: 16)
    }

    private func shortDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "MMM d, HH:mm"
        f.locale = Locale(identifier: "en_US")
        return f.string(from: date)
    }
}

struct HomeEmptyWorkoutsCard: View {
    let onLog: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Image(HomeImage.swimmer)
                .resizable()
                .scaledToFit()
                .frame(height: 80)
                .opacity(0.7)
            Text("No workouts yet")
                .font(.headline)
                .foregroundColor(.swimDeep)
            Text("Start tracking your pool sessions today.")
                .font(.caption)
                .foregroundColor(.swimMuted)
                .multilineTextAlignment(.center)
            Button(action: onLog) {
                Text("Log first swim")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.swimGradientActive)
                    .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .swimCard(padding: 0, radius: 16)
    }
}
