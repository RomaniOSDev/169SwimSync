//
//  FilterSortBar.swift
//  169SwimSync
//

import SwiftUI

struct SessionFilterSortBar: View {
    @ObservedObject var viewModel: SwimSyncViewModel
    @Binding var showFilters: Bool

    var body: some View {
        VStack(spacing: 12) {
            SwimSearchField(placeholder: "Search workouts...", text: $viewModel.sessionFilters.searchText)

            HStack(spacing: 10) {
                Button {
                    withAnimation(.spring(response: 0.35)) { showFilters.toggle() }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                        Text("Filters")
                            .font(.subheadline.weight(.semibold))
                        if hasActiveFilters {
                            Circle()
                                .fill(Color.orange)
                                .frame(width: 8, height: 8)
                        }
                    }
                    .foregroundColor(showFilters ? .white : .swimDeep)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background {
                        if showFilters {
                            Capsule().fill(Color.swimGradientActive)
                        } else {
                            Capsule().fill(Color.swimCard)
                        }
                    }
                    .overlay(Capsule().stroke(Color.swimBorder, lineWidth: showFilters ? 0 : 1))
                }

                Menu {
                    ForEach(SessionSortOption.allCases) { option in
                        Button {
                            viewModel.sessionSort = option
                        } label: {
                            if viewModel.sessionSort == option {
                                Label(option.rawValue, systemImage: "checkmark")
                            } else {
                                Text(option.rawValue)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.up.arrow.down.circle.fill")
                        Text("Sort")
                            .font(.subheadline.weight(.semibold))
                    }
                    .foregroundColor(.swimDeep)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.swimCard)
                    .clipShape(Capsule())
                    .overlay(Capsule().stroke(Color.swimBorder, lineWidth: 1))
                }

                Spacer()
            }

            if showFilters {
                filterPanel
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private var hasActiveFilters: Bool {
        viewModel.sessionFilters.stroke != nil
            || viewModel.sessionFilters.favoritesOnly
            || viewModel.sessionFilters.dateFrom != nil
            || viewModel.sessionFilters.dateTo != nil
            || viewModel.sessionFilters.selectedTag != nil
    }

    private var filterPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Stroke")
                .font(.caption.weight(.semibold))
                .foregroundColor(.swimMuted)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    SwimChipButton(title: "All", isSelected: viewModel.sessionFilters.stroke == nil) {
                        viewModel.sessionFilters.stroke = nil
                    }
                    ForEach(SwimStroke.allCases, id: \.self) { stroke in
                        SwimChipButton(title: stroke.rawValue, isSelected: viewModel.sessionFilters.stroke == stroke) {
                            viewModel.sessionFilters.stroke = stroke
                        }
                    }
                }
            }

            Toggle(isOn: $viewModel.sessionFilters.favoritesOnly) {
                Label("Favorites only", systemImage: "star.fill")
                    .font(.subheadline)
            }
            .tint(.swimActive)

            if !viewModel.allTags.isEmpty {
                Text("Tags")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.swimMuted)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        SwimChipButton(title: "All", isSelected: viewModel.sessionFilters.selectedTag == nil) {
                            viewModel.sessionFilters.selectedTag = nil
                        }
                        ForEach(viewModel.allTags, id: \.self) { tag in
                            SwimChipButton(title: "#\(tag)", isSelected: viewModel.sessionFilters.selectedTag == tag) {
                                viewModel.sessionFilters.selectedTag = tag
                            }
                        }
                    }
                }
            }

            Button("Clear all filters") {
                viewModel.sessionFilters = SessionFilterState()
            }
            .font(.subheadline.weight(.semibold))
            .foregroundColor(.swimActive)
        }
        .swimCard()
    }
}

struct RecordFilterBar: View {
    @ObservedObject var viewModel: SwimSyncViewModel

    var body: some View {
        VStack(spacing: 12) {
            SwimSearchField(placeholder: "Search records...", text: $viewModel.recordFilters.searchText)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    SwimChipButton(title: "All", isSelected: viewModel.recordFilters.stroke == nil) {
                        viewModel.recordFilters.stroke = nil
                    }
                    ForEach(SwimStroke.allCases, id: \.self) { stroke in
                        SwimChipButton(title: stroke.rawValue, isSelected: viewModel.recordFilters.stroke == stroke) {
                            viewModel.recordFilters.stroke = stroke
                        }
                    }
                }
            }
        }
    }
}
