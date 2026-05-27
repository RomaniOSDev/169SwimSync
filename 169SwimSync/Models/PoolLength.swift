//
//  PoolLength.swift
//  169SwimSync
//

import Foundation

enum PoolLength: String, CaseIterable, Codable {
    case short = "25 m"
    case olympic = "50 m"
    case custom = "Custom"

    var meters: Int {
        switch self {
        case .short: return 25
        case .olympic: return 50
        case .custom: return 0
        }
    }
}
