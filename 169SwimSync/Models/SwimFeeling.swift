//
//  SwimFeeling.swift
//  169SwimSync
//

import SwiftUI

enum SwimFeeling: String, CaseIterable, Codable {
    case great = "Great"
    case good = "Good"
    case normal = "Normal"
    case tired = "Tired"
    case exhausted = "Exhausted"

    var color: Color {
        switch self {
        case .great: return .swimActive
        case .good: return .swimActive.opacity(0.8)
        case .normal: return .swimDeep
        case .tired: return .swimDeep.opacity(0.7)
        case .exhausted: return .swimDeep.opacity(0.5)
        }
    }
}
