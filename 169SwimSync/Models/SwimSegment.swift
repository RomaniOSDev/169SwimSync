//
//  SwimSegment.swift
//  169SwimSync
//

import Foundation

struct SwimSegment: Identifiable, Codable, Equatable {
    let id: UUID
    var distance: Int
    var duration: Int
    var restSeconds: Int
    var stroke: SwimStroke?

    init(
        id: UUID = UUID(),
        distance: Int,
        duration: Int,
        restSeconds: Int = 0,
        stroke: SwimStroke? = nil
    ) {
        self.id = id
        self.distance = distance
        self.duration = duration
        self.restSeconds = restSeconds
        self.stroke = stroke
    }
}
