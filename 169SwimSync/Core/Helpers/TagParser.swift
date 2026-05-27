//
//  TagParser.swift
//  169SwimSync
//

import Foundation

enum TagParser {
    static func extractTags(from text: String) -> [String] {
        let pattern = #"#(\w+)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
        let range = NSRange(text.startIndex..., in: text)
        return regex.matches(in: text, range: range).compactMap { match -> String? in
            guard match.numberOfRanges > 1,
                  let tagRange = Range(match.range(at: 1), in: text) else { return nil }
            return String(text[tagRange]).lowercased()
        }
    }

    static func allTags(in sessions: [SwimSession]) -> [String] {
        Array(Set(sessions.flatMap(\.tags))).sorted()
    }
}
