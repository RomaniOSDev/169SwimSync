//
//  SessionSortOption.swift
//  169SwimSync
//

import Foundation

enum SessionSortOption: String, CaseIterable, Identifiable {
    case dateNewest = "Date (newest)"
    case dateOldest = "Date (oldest)"
    case distanceHigh = "Distance (high)"
    case distanceLow = "Distance (low)"
    case paceFast = "Pace (fastest)"
    case paceSlow = "Pace (slowest)"
    case feeling = "Feeling"

    var id: String { rawValue }
}

struct SessionFilterState: Equatable {
    var searchText: String = ""
    var stroke: SwimStroke?
    var favoritesOnly: Bool = false
    var dateFrom: Date?
    var dateTo: Date?
    var selectedTag: String?
}

struct RecordFilterState: Equatable {
    var searchText: String = ""
    var stroke: SwimStroke?
}
