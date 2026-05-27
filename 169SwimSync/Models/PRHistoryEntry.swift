//
//  PRHistoryEntry.swift
//  169SwimSync
//

import Foundation

struct PRHistoryEntry: Identifiable, Codable {
    let id: UUID
    let recordId: UUID
    var stroke: SwimStroke
    var distance: Int
    var previousTime: Int?
    var newTime: Int
    var date: Date

    var improvementSeconds: Int? {
        guard let previous = previousTime else { return nil }
        return previous - newTime
    }
}
