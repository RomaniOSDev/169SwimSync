//
//  PersonalRecord.swift
//  169SwimSync
//

import Foundation

struct PersonalRecord: Identifiable, Codable {
    let id: UUID
    var stroke: SwimStroke
    var distance: Int
    var time: Int
    var date: Date

    var formattedTime: String {
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
