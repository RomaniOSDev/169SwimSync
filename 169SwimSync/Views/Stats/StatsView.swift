//
//  StatsView.swift
//  169SwimSync
//

import SwiftUI
import Charts

struct StatsView: View {
    @ObservedObject var viewModel: SwimSyncViewModel
    private let gridColumns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    private var maxStrokeDistance: Int {
        viewModel.strokeStats.map(\.distance).max() ?? 1
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    SwimScreenHeader(
                        imageName: HomeImage.timer,
                        title: "Statistics",
                        subtitle: "Trends, zones & weekly volume"
                    )
                    .padding(.horizontal)

                    LazyVGrid(columns: gridColumns, spacing: 12) {
                        StatCard(title: "Total meters", value: "\(viewModel.totalDistance)", icon: "drop.fill", color: .swimActive, compact: true)
                        StatCard(title: "Sessions", value: "\(viewModel.totalSessions)", icon: "figure.pool.swim", color: .swimActive, compact: true)
                        StatCard(title: "Best stroke", value: viewModel.bestStroke?.rawValue ?? "—", icon: "star.fill", color: .swimDeep, compact: true)
                        StatCard(title: "Longest", value: viewModel.longestSessionFormatted, icon: "trophy.fill", color: .swimActive, compact: true)
                    }
                    .padding(.horizontal)

                    SwimPanel(title: "Trends", subtitle: "This week vs last week") {
                        if viewModel.trendComparisons.isEmpty {
                            Text("Need more data")
                                .foregroundColor(.swimMuted)
                        } else {
                            ForEach(Array(viewModel.trendComparisons.enumerated()), id: \.offset) { index, trend in
                                TrendCell(trend: trend)
                                if index < viewModel.trendComparisons.count - 1 {
                                    Divider().opacity(0.5)
                                }
                            }
                        }
                    }

                    SwimPanel(title: "Activity", subtitle: "Last 12 weeks · darker = more meters") {
                        ActivityHeatmapView(days: viewModel.activityHeatmap)
                        heatmapLegend
                    }

                    SwimPanel(title: "By stroke", subtitle: "Total distance split") {
                        if viewModel.strokeStats.isEmpty {
                            Text("Log workouts to see breakdown")
                                .font(.subheadline)
                                .foregroundColor(.swimMuted)
                        } else {
                            ForEach(viewModel.strokeStats) { stat in
                                StrokeStatRow(
                                    name: stat.name,
                                    icon: stat.icon,
                                    distance: stat.distance,
                                    maxDistance: maxStrokeDistance
                                )
                            }
                        }
                    }

                    SwimPanel(title: "Training zones", subtitle: "Based on RPE or heart rate") {
                        zoneContent
                    }

                    SwimPanel(title: "Weekly volume", subtitle: "Meters per week") {
                        Chart(viewModel.weeklyDistanceData) { data in
                            BarMark(
                                x: .value("Week", data.week),
                                y: .value("Meters", data.distance)
                            )
                            .foregroundStyle(Color.swimGradientActive)
                            .cornerRadius(6)
                        }
                        .frame(height: 160)
                        .chartXAxis {
                            AxisMarks { _ in
                                AxisValueLabel()
                                    .font(.system(size: 9, weight: .medium))
                                    .foregroundStyle(Color.swimMuted)
                            }
                        }
                    }
                }
                .padding(.vertical, 8)
            }
            .swimScreen()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var heatmapLegend: some View {
        HStack(spacing: 8) {
            Text("Less")
                .font(.caption2)
                .foregroundColor(.swimMuted)
            ForEach(0..<5, id: \.self) { level in
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(heatmapColor(level))
                    .frame(width: 14, height: 14)
            }
            Text("More")
                .font(.caption2)
                .foregroundColor(.swimMuted)
        }
    }

    @ViewBuilder
    private var zoneContent: some View {
        if viewModel.zoneVolumes.isEmpty {
            SwimEmptyState(
                icon: "bolt.heart",
                title: "No zone data",
                message: "Add RPE or heart rate when logging workouts."
            )
        } else {
            Chart(viewModel.zoneVolumes) { item in
                SectorMark(
                    angle: .value("Meters", item.distance),
                    innerRadius: .ratio(0.55),
                    angularInset: 2
                )
                .foregroundStyle(by: .value("Zone", item.zone.rawValue))
                .cornerRadius(4)
            }
            .frame(height: 200)
            .chartForegroundStyleScale([
                TrainingZone.light.rawValue: Color.swimActive.opacity(0.45),
                TrainingZone.medium.rawValue: Color.swimActive,
                TrainingZone.heavy.rawValue: Color.swimDeep
            ])

            ForEach(viewModel.zoneVolumes) { z in
                HStack {
                    Circle()
                        .fill(zoneColor(z.zone))
                        .frame(width: 10, height: 10)
                    Text(z.zone.rawValue)
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.swimDeep)
                    Spacer()
                    Text("\(z.distance) m · \(Int(z.percentage * 100))%")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.swimActive)
                }
            }
        }
    }

    private func heatmapColor(_ level: Int) -> Color {
        switch level {
        case 0: return Color.swimActive.opacity(0.12)
        case 1: return Color.swimActive.opacity(0.35)
        case 2: return Color.swimActive.opacity(0.55)
        case 3: return Color.swimActive.opacity(0.78)
        default: return Color.swimActive
        }
    }

    private func zoneColor(_ zone: TrainingZone) -> Color {
        switch zone {
        case .light: return Color.swimActive.opacity(0.5)
        case .medium: return Color.swimActive
        case .heavy: return Color.swimDeep
        }
    }
}
