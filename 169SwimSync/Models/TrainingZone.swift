//
//  TrainingZone.swift
//  169SwimSync
//

import Foundation

enum TrainingZone: String, CaseIterable, Identifiable, Codable {
    case light = "Light"
    case medium = "Medium"
    case heavy = "Heavy"

    var id: String { rawValue }

    static func zone(rpe: Int?, heartRate: Int?) -> TrainingZone {
        if let rpe {
            switch rpe {
            case 1...3: return .light
            case 4...6: return .medium
            default: return .heavy
            }
        }
        if let hr = heartRate {
            switch hr {
            case ..<120: return .light
            case 120...150: return .medium
            default: return .heavy
            }
        }
        return .medium
    }
}
