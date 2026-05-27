//
//  SwimGoalType.swift
//  169SwimSync
//

import Foundation

enum SwimGoalType: String, CaseIterable, Codable {
    case distanceOnly = "Distance"
    case sessionsOnly = "Sessions"
    case combo = "Combo"
    case weeklySwims = "Weekly swims"

    var description: String {
        switch self {
        case .distanceOnly: return "Reach a total distance"
        case .sessionsOnly: return "Complete a number of sessions"
        case .combo: return "Distance and sessions together"
        case .weeklySwims: return "Swim N times per week"
        }
    }
}
