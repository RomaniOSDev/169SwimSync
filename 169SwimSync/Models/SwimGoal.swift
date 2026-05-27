//
//  SwimGoal.swift
//  169SwimSync
//

import Foundation

struct SwimGoal: Identifiable, Codable {
    let id: UUID
    var title: String
    var goalType: SwimGoalType
    var targetDistance: Int
    var currentDistance: Int
    var targetSessions: Int
    var currentSessions: Int
    var weeklySwimTarget: Int
    var deadline: Date?
    var isCompleted: Bool
    let createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        goalType: SwimGoalType = .combo,
        targetDistance: Int,
        currentDistance: Int = 0,
        targetSessions: Int,
        currentSessions: Int = 0,
        weeklySwimTarget: Int = 3,
        deadline: Date? = nil,
        isCompleted: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.goalType = goalType
        self.targetDistance = targetDistance
        self.currentDistance = currentDistance
        self.targetSessions = targetSessions
        self.currentSessions = currentSessions
        self.weeklySwimTarget = weeklySwimTarget
        self.deadline = deadline
        self.isCompleted = isCompleted
        self.createdAt = createdAt
    }

    enum CodingKeys: String, CodingKey {
        case id, title, goalType, targetDistance, currentDistance
        case targetSessions, currentSessions, weeklySwimTarget, deadline, isCompleted, createdAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(UUID.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        goalType = try c.decodeIfPresent(SwimGoalType.self, forKey: .goalType) ?? .combo
        targetDistance = try c.decode(Int.self, forKey: .targetDistance)
        currentDistance = try c.decode(Int.self, forKey: .currentDistance)
        targetSessions = try c.decode(Int.self, forKey: .targetSessions)
        currentSessions = try c.decode(Int.self, forKey: .currentSessions)
        weeklySwimTarget = try c.decodeIfPresent(Int.self, forKey: .weeklySwimTarget) ?? 3
        deadline = try c.decodeIfPresent(Date.self, forKey: .deadline)
        isCompleted = try c.decode(Bool.self, forKey: .isCompleted)
        createdAt = try c.decode(Date.self, forKey: .createdAt)
    }

    var distanceProgress: Double {
        guard targetDistance > 0, goalType != .sessionsOnly, goalType != .weeklySwims else { return 0 }
        return min(Double(currentDistance) / Double(targetDistance), 1.0)
    }

    var sessionsProgress: Double {
        guard targetSessions > 0, goalType != .distanceOnly, goalType != .weeklySwims else { return 0 }
        return min(Double(currentSessions) / Double(targetSessions), 1.0)
    }

    var weeklyProgress: Double {
        guard weeklySwimTarget > 0, goalType == .weeklySwims else { return 0 }
        return min(Double(currentSessions) / Double(weeklySwimTarget), 1.0)
    }
}
