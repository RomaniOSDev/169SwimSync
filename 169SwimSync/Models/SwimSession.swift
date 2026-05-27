//
//  SwimSession.swift
//  169SwimSync
//

import Foundation

struct SwimSession: Identifiable, Codable {
    let id: UUID
    var date: Date
    var stroke: SwimStroke
    var distance: Int
    var duration: Int
    var poolLength: PoolLength
    var customPoolMeters: Int?
    var avgHeartRate: Int?
    var calories: Int?
    var feeling: SwimFeeling
    var rpe: Int?
    var notes: String?
    var tags: [String]
    var segments: [SwimSegment]
    var isFavorite: Bool
    var newPRDistances: [Int]
    let createdAt: Date

    init(
        id: UUID = UUID(),
        date: Date = Date(),
        stroke: SwimStroke,
        distance: Int,
        duration: Int,
        poolLength: PoolLength,
        customPoolMeters: Int? = nil,
        avgHeartRate: Int? = nil,
        calories: Int? = nil,
        feeling: SwimFeeling,
        rpe: Int? = nil,
        notes: String? = nil,
        tags: [String] = [],
        segments: [SwimSegment] = [],
        isFavorite: Bool = false,
        newPRDistances: [Int] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.date = date
        self.stroke = stroke
        self.distance = distance
        self.duration = duration
        self.poolLength = poolLength
        self.customPoolMeters = customPoolMeters
        self.avgHeartRate = avgHeartRate
        self.calories = calories
        self.feeling = feeling
        self.rpe = rpe
        self.notes = notes
        self.tags = tags
        self.segments = segments
        self.isFavorite = isFavorite
        self.newPRDistances = newPRDistances
        self.createdAt = createdAt
    }

    enum CodingKeys: String, CodingKey {
        case id, date, stroke, distance, duration, poolLength, customPoolMeters
        case avgHeartRate, calories, feeling, rpe, notes, tags, segments
        case isFavorite, newPRDistances, createdAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        date = try c.decode(Date.self, forKey: .date)
        stroke = try c.decode(SwimStroke.self, forKey: .stroke)
        distance = try c.decode(Int.self, forKey: .distance)
        duration = try c.decode(Int.self, forKey: .duration)
        poolLength = try c.decode(PoolLength.self, forKey: .poolLength)
        customPoolMeters = try c.decodeIfPresent(Int.self, forKey: .customPoolMeters)
        avgHeartRate = try c.decodeIfPresent(Int.self, forKey: .avgHeartRate)
        calories = try c.decodeIfPresent(Int.self, forKey: .calories)
        feeling = try c.decode(SwimFeeling.self, forKey: .feeling)
        rpe = try c.decodeIfPresent(Int.self, forKey: .rpe)
        notes = try c.decodeIfPresent(String.self, forKey: .notes)
        tags = try c.decodeIfPresent([String].self, forKey: .tags) ?? TagParser.extractTags(from: notes ?? "")
        segments = try c.decodeIfPresent([SwimSegment].self, forKey: .segments) ?? []
        isFavorite = try c.decodeIfPresent(Bool.self, forKey: .isFavorite) ?? false
        newPRDistances = try c.decodeIfPresent([Int].self, forKey: .newPRDistances) ?? []
        createdAt = try c.decodeIfPresent(Date.self, forKey: .createdAt) ?? date
    }

    var effectivePoolMeters: Int {
        if poolLength == .custom, let custom = customPoolMeters, custom > 0 {
            return custom
        }
        return poolLength.meters > 0 ? poolLength.meters : 25
    }

    var laps: Int {
        guard effectivePoolMeters > 0 else { return 0 }
        return distance / effectivePoolMeters
    }

    var pacePer100m: Int {
        guard distance > 0 else { return 0 }
        return Int(Double(duration) / Double(distance) * 100)
    }

    var formattedPace: String {
        let minutes = pacePer100m / 60
        let seconds = pacePer100m % 60
        return String(format: "%d:%02d /100m", minutes, seconds)
    }

    var formattedDuration: String {
        let minutes = duration / 60
        let seconds = duration % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    var speed: Double {
        guard duration > 0 else { return 0 }
        return Double(distance) / Double(duration) * 3.6
    }

    var trainingZone: TrainingZone {
        TrainingZone.zone(rpe: rpe, heartRate: avgHeartRate)
    }

    var hasNewPR: Bool { !newPRDistances.isEmpty }

    static func totals(from segments: [SwimSegment]) -> (distance: Int, duration: Int) {
        let distance = segments.reduce(0) { $0 + $1.distance }
        let duration = segments.reduce(0) { $0 + $1.duration }
        return (distance, duration)
    }
}
