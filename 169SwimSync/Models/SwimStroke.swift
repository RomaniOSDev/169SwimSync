//
//  SwimStroke.swift
//  169SwimSync
//

import Foundation

enum SwimStroke: String, CaseIterable, Codable {
    case freestyle = "Freestyle"
    case breaststroke = "Breaststroke"
    case backstroke = "Backstroke"
    case butterfly = "Butterfly"
    case medley = "Medley"

    var icon: String {
        switch self {
        case .freestyle: return "wave.3.right"
        case .breaststroke: return "wave.3.left"
        case .backstroke: return "wave.3.backward"
        case .butterfly: return "wave.3.forward"
        case .medley: return "water.waves"
        }
    }

    var difficulty: Int {
        switch self {
        case .freestyle: return 2
        case .breaststroke: return 3
        case .backstroke: return 2
        case .butterfly: return 5
        case .medley: return 4
        }
    }
}
