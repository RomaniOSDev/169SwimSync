//
//  WorkoutTemplate.swift
//  169SwimSync
//

import Foundation

struct WorkoutTemplate: Identifiable, Equatable {
    let id: UUID
    let name: String
    let stroke: SwimStroke
    let distance: Int
    let duration: Int
    let segments: [SwimSegment]
    let suggestedRPE: Int
    let suggestedNotes: String

    static let builtIn: [WorkoutTemplate] = [
        WorkoutTemplate(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000001")!,
            name: "Easy 1500 freestyle",
            stroke: .freestyle,
            distance: 1500,
            duration: 1800,
            segments: [],
            suggestedRPE: 4,
            suggestedNotes: "#endurance Easy aerobic set"
        ),
        WorkoutTemplate(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000002")!,
            name: "Sprint 10×50",
            stroke: .freestyle,
            distance: 500,
            duration: 720,
            segments: (1...10).map { _ in
                SwimSegment(distance: 50, duration: 45, restSeconds: 20, stroke: .freestyle)
            },
            suggestedRPE: 8,
            suggestedNotes: "#technique Sprint intervals"
        ),
        WorkoutTemplate(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000003")!,
            name: "8×100 endurance",
            stroke: .freestyle,
            distance: 800,
            duration: 960,
            segments: (1...8).map { _ in
                SwimSegment(distance: 100, duration: 95, restSeconds: 15, stroke: .freestyle)
            },
            suggestedRPE: 6,
            suggestedNotes: "#endurance Threshold repeats"
        ),
        WorkoutTemplate(
            id: UUID(uuidString: "00000000-0000-0000-0000-000000000004")!,
            name: "2000 steady",
            stroke: .freestyle,
            distance: 2000,
            duration: 2400,
            segments: [],
            suggestedRPE: 5,
            suggestedNotes: "#endurance Long steady swim"
        )
    ]
}
