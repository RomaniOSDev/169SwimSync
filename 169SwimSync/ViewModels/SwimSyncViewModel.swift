//
//  SwimSyncViewModel.swift
//  169SwimSync
//

import Foundation
import Combine

@MainActor
final class SwimSyncViewModel: ObservableObject {
    @Published var sessions: [SwimSession] = []
    @Published var records: [PersonalRecord] = []
    @Published var goals: [SwimGoal] = []
    @Published var prHistory: [PRHistoryEntry] = []
    @Published var achievements: [Achievement] = Achievement.catalog

    @Published var sessionFilters = SessionFilterState()
    @Published var recordFilters = RecordFilterState()
    @Published var sessionSort: SessionSortOption = .dateNewest

    @Published var weeklyGoalMeters: Int = 5000
    @Published var defaultPoolLength: PoolLength = .olympic
    @Published var reminderEnabled: Bool = false
    @Published var reminderHour: Int = 18
    @Published var reminderMinute: Int = 0

    // MARK: - Aggregates

    var totalDistance: Int { sessions.reduce(0) { $0 + $1.distance } }
    var totalSessions: Int { sessions.count }
    var totalTime: Int { sessions.reduce(0) { $0 + $1.duration } }
    var totalHours: Int { totalTime / 3600 }

    var averagePace: Int {
        guard !sessions.isEmpty else { return 0 }
        return sessions.reduce(0) { $0 + $1.pacePer100m } / sessions.count
    }

    var averagePaceFormatted: String {
        let m = averagePace / 60, s = averagePace % 60
        return String(format: "%d:%02d /100m", m, s)
    }

    var weeklyDistance: Int {
        let cal = Calendar.current
        guard let weekAgo = cal.date(byAdding: .day, value: -7, to: Date()) else { return 0 }
        return sessions.filter { $0.date >= weekAgo }.reduce(0) { $0 + $1.distance }
    }

    var weeklyGoal: Int { weeklyGoalMeters }

    var weeklyProgress: Double {
        guard weeklyGoal > 0 else { return 0 }
        return min(Double(weeklyDistance) / Double(weeklyGoal), 1.0)
    }

    var currentStreak: Int {
        let cal = Calendar.current
        var streak = 0
        var day = cal.startOfDay(for: Date())
        while true {
            let hasSession = sessions.contains { cal.isDate($0.date, inSameDayAs: day) }
            if hasSession {
                streak += 1
                guard let prev = cal.date(byAdding: .day, value: -1, to: day) else { break }
                day = prev
            } else if streak == 0, let yesterday = cal.date(byAdding: .day, value: -1, to: day) {
                let hadYesterday = sessions.contains { cal.isDate($0.date, inSameDayAs: yesterday) }
                if hadYesterday {
                    day = yesterday
                    continue
                }
            }
            break
        }
        return streak
    }

    var bestStroke: SwimStroke? {
        Dictionary(grouping: sessions, by: \.stroke)
            .mapValues { $0.reduce(0) { $0 + $1.distance } }
            .max { $0.value < $1.value }?.key
    }

    var longestSession: Int { sessions.map(\.distance).max() ?? 0 }
    var longestSessionFormatted: String { "\(longestSession) m" }

    var allTags: [String] { TagParser.allTags(in: sessions) }

    var filteredSessions: [SwimSession] {
        applyFilters(to: sessions, filters: sessionFilters)
            .sorted(by: sortComparator(sessionSort))
    }

    var filteredRecords: [PersonalRecord] {
        var list = records
        if let stroke = recordFilters.stroke {
            list = list.filter { $0.stroke == stroke }
        }
        let q = recordFilters.searchText.trimmingCharacters(in: .whitespaces).lowercased()
        if !q.isEmpty {
            list = list.filter {
                $0.stroke.rawValue.lowercased().contains(q) || "\($0.distance)".contains(q)
            }
        }
        return list.sorted { $0.distance < $1.distance }
    }

    var recordsByStroke: [SwimStroke: [PersonalRecord]] {
        Dictionary(grouping: filteredRecords, by: \.stroke)
    }

    var unlockedAchievements: [Achievement] {
        achievements.filter(\.isUnlocked)
    }

    struct StrokeStat: Identifiable {
        let id = UUID()
        let name: String
        let icon: String
        let distance: Int
    }

    var strokeStats: [StrokeStat] {
        Dictionary(grouping: sessions, by: \.stroke).map { stroke, list in
            StrokeStat(name: stroke.rawValue, icon: stroke.icon, distance: list.reduce(0) { $0 + $1.distance })
        }.sorted { $0.distance > $1.distance }
    }

    struct WeeklyDistance: Identifiable {
        let id = UUID()
        let week: String
        let distance: Int
    }

    var weeklyDistanceData: [WeeklyDistance] {
        let cal = Calendar.current
        return (0..<8).compactMap { cal.date(byAdding: .weekOfYear, value: -$0, to: Date()) }
            .reversed()
            .map { weekStart in
                let weekEnd = cal.date(byAdding: .day, value: 7, to: weekStart) ?? weekStart
                let d = sessions.filter { $0.date >= weekStart && $0.date < weekEnd }.reduce(0) { $0 + $1.distance }
                let f = DateFormatter()
                f.dateFormat = "dd.MM"
                return WeeklyDistance(week: "\(f.string(from: weekStart))", distance: d)
            }
    }

    struct DayActivity: Identifiable {
        let id: String
        let date: Date
        let distance: Int
        let level: Int
    }

    var activityHeatmap: [DayActivity] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        return (0..<84).compactMap { cal.date(byAdding: .day, value: -$0, to: today) }
            .reversed()
            .map { day in
                let d = sessions.filter { cal.isDate($0.date, inSameDayAs: day) }.reduce(0) { $0 + $1.distance }
                let level: Int
                switch d {
                case 0: level = 0
                case 1...500: level = 1
                case 501...1500: level = 2
                case 1501...3000: level = 3
                default: level = 4
                }
                let f = DateFormatter()
                f.dateFormat = "yyyy-MM-dd"
                return DayActivity(id: f.string(from: day), date: day, distance: d, level: level)
            }
    }

    struct TrendComparison: Identifiable {
        let id = UUID()
        let title: String
        let current: String
        let previous: String
        let improved: Bool
    }

    var trendComparisons: [TrendComparison] {
        let cal = Calendar.current
        let now = Date()
        guard let thisWeek = cal.date(byAdding: .day, value: -7, to: now),
              let lastWeek = cal.date(byAdding: .day, value: -14, to: now) else { return [] }

        let thisDist = sessions.filter { $0.date >= thisWeek }.reduce(0) { $0 + $1.distance }
        let lastDist = sessions.filter { $0.date >= lastWeek && $0.date < thisWeek }.reduce(0) { $0 + $1.distance }
        let thisPace = avgPace(sessions.filter { $0.date >= thisWeek })
        let lastPace = avgPace(sessions.filter { $0.date >= lastWeek && $0.date < thisWeek })

        return [
            TrendComparison(
                title: "Distance (7 days)",
                current: "\(thisDist) m",
                previous: "\(lastDist) m",
                improved: thisDist >= lastDist
            ),
            TrendComparison(
                title: "Avg pace (7 days)",
                current: formatPace(thisPace),
                previous: formatPace(lastPace),
                improved: thisPace > 0 && (lastPace == 0 || thisPace < lastPace)
            )
        ]
    }

    struct ZoneVolume: Identifiable {
        let id = UUID()
        let zone: TrainingZone
        let distance: Int
        let percentage: Double
    }

    var zoneVolumes: [ZoneVolume] {
        let grouped = Dictionary(grouping: sessions, by: \.trainingZone)
        let total = max(totalDistance, 1)
        return TrainingZone.allCases.compactMap { zone in
            let d = grouped[zone]?.reduce(0) { $0 + $1.distance } ?? 0
            guard d > 0 else { return nil }
            return ZoneVolume(zone: zone, distance: d, percentage: Double(d) / Double(total))
        }
    }

    func prHistory(for record: PersonalRecord) -> [PRHistoryEntry] {
        prHistory.filter { $0.stroke == record.stroke && $0.distance == record.distance }
            .sorted { $0.date > $1.date }
    }

    // MARK: - Session CRUD

    @discardableResult
    func addSession(_ session: SwimSession) -> SwimSession {
        var s = session
        let prs = checkForNewRecords(session)
        s.newPRDistances = prs
        sessions.append(s)
        updateGoals(with: s)
        refreshAchievements()
        saveAll()
        return s
    }

    func updateSession(_ session: SwimSession) {
        guard let i = sessions.firstIndex(where: { $0.id == session.id }) else { return }
        var s = session
        s.tags = mergedTags(notes: s.notes, explicit: s.tags)
        sessions[i] = s
        saveAll()
    }

    func deleteSession(_ session: SwimSession) {
        sessions.removeAll { $0.id == session.id }
        saveAll()
    }

    func toggleFavorite(_ session: SwimSession) {
        guard let i = sessions.firstIndex(where: { $0.id == session.id }) else { return }
        sessions[i].isFavorite.toggle()
        saveAll()
    }

    // MARK: - Records

    func addRecord(_ record: PersonalRecord) {
        if let idx = records.firstIndex(where: { $0.stroke == record.stroke && $0.distance == record.distance }) {
            let prev = records[idx].time
            if record.time < prev {
                prHistory.append(PRHistoryEntry(
                    id: UUID(), recordId: records[idx].id, stroke: record.stroke,
                    distance: record.distance, previousTime: prev, newTime: record.time, date: record.date
                ))
                records[idx] = PersonalRecord(id: records[idx].id, stroke: record.stroke, distance: record.distance, time: record.time, date: record.date)
            }
        } else {
            records.append(record)
            prHistory.append(PRHistoryEntry(
                id: UUID(), recordId: record.id, stroke: record.stroke,
                distance: record.distance, previousTime: nil, newTime: record.time, date: record.date
            ))
        }
        refreshAchievements()
        saveAll()
    }

    func deleteRecord(_ record: PersonalRecord) {
        records.removeAll { $0.id == record.id }
        saveAll()
    }

    // MARK: - Goals

    func addGoal(_ goal: SwimGoal) {
        goals.append(goal)
        saveAll()
    }

    func deleteGoal(_ goal: SwimGoal) {
        goals.removeAll { $0.id == goal.id }
        saveAll()
    }

    func completeGoal(_ goal: SwimGoal) {
        guard let i = goals.firstIndex(where: { $0.id == goal.id }) else { return }
        goals[i].isCompleted = true
        refreshAchievements()
        saveAll()
    }

    func weeklySessionsCount() -> Int {
        let cal = Calendar.current
        guard let start = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date())) else { return 0 }
        return sessions.filter { $0.date >= start }.count
    }

    // MARK: - Settings / Reminders

    func applyReminderSettings() async {
        if reminderEnabled {
            let ok = await NotificationManager.requestAuthorization()
            if ok {
                NotificationManager.scheduleDailyReminder(hour: reminderHour, minute: reminderMinute)
            }
        } else {
            NotificationManager.cancelReminders()
        }
    }

    // MARK: - Filtering

    func applyFilters(to list: [SwimSession], filters: SessionFilterState) -> [SwimSession] {
        var r = list
        let q = filters.searchText.trimmingCharacters(in: .whitespaces).lowercased()
        if !q.isEmpty {
            r = r.filter {
                $0.stroke.rawValue.lowercased().contains(q)
                || $0.notes?.lowercased().contains(q) == true
                || $0.tags.contains(where: { $0.contains(q) })
                || "\($0.distance)".contains(q)
            }
        }
        if let stroke = filters.stroke { r = r.filter { $0.stroke == stroke } }
        if filters.favoritesOnly { r = r.filter(\.isFavorite) }
        if let from = filters.dateFrom { r = r.filter { $0.date >= from } }
        if let to = filters.dateTo {
            let end = Calendar.current.date(byAdding: .day, value: 1, to: to) ?? to
            r = r.filter { $0.date < end }
        }
        if let tag = filters.selectedTag { r = r.filter { $0.tags.contains(tag) } }
        return r
    }

    func sortComparator(_ option: SessionSortOption) -> (SwimSession, SwimSession) -> Bool {
        switch option {
        case .dateNewest: return { $0.date > $1.date }
        case .dateOldest: return { $0.date < $1.date }
        case .distanceHigh: return { $0.distance > $1.distance }
        case .distanceLow: return { $0.distance < $1.distance }
        case .paceFast: return { $0.pacePer100m < $1.pacePer100m && $0.pacePer100m > 0 }
        case .paceSlow: return { $0.pacePer100m > $1.pacePer100m }
        case .feeling: return { $0.feeling.rawValue < $1.feeling.rawValue }
        }
    }

    func buildSession(
        stroke: SwimStroke,
        distance: Int,
        duration: Int,
        poolLength: PoolLength,
        customPoolMeters: Int?,
        avgHeartRate: Int?,
        calories: Int?,
        feeling: SwimFeeling,
        rpe: Int?,
        notes: String?,
        segments: [SwimSegment],
        isFavorite: Bool,
        date: Date = Date(),
        existingId: UUID? = nil,
        createdAt: Date? = nil
    ) -> SwimSession {
        let segs = segments
        let (dist, dur) = segs.isEmpty ? (distance, duration) : SwimSession.totals(from: segs)
        let tags = mergedTags(notes: notes, explicit: TagParser.extractTags(from: notes ?? ""))
        return SwimSession(
            id: existingId ?? UUID(),
            date: date,
            stroke: stroke,
            distance: dist,
            duration: dur,
            poolLength: poolLength,
            customPoolMeters: customPoolMeters,
            avgHeartRate: avgHeartRate,
            calories: calories,
            feeling: feeling,
            rpe: rpe,
            notes: notes,
            tags: tags,
            segments: segs,
            isFavorite: isFavorite,
            createdAt: createdAt ?? Date()
        )
    }

    private func mergedTags(notes: String?, explicit: [String]) -> [String] {
        Array(Set(explicit + TagParser.extractTags(from: notes ?? ""))).sorted()
    }

    @discardableResult
    private func checkForNewRecords(_ session: SwimSession) -> [Int] {
        let distances = [50, 100, 200, 400, 800, 1500]
        var newPRs: [Int] = []
        for dist in distances where session.distance >= dist {
            if let rec = records.first(where: { $0.stroke == session.stroke && $0.distance == dist }) {
                if session.duration < rec.time {
                    newPRs.append(dist)
                    prHistory.append(PRHistoryEntry(
                        id: UUID(), recordId: rec.id, stroke: session.stroke, distance: dist,
                        previousTime: rec.time, newTime: session.duration, date: session.date
                    ))
                    if let i = records.firstIndex(where: { $0.id == rec.id }) {
                        records[i] = PersonalRecord(id: rec.id, stroke: session.stroke, distance: dist, time: session.duration, date: session.date)
                    }
                }
            } else {
                newPRs.append(dist)
                let rec = PersonalRecord(id: UUID(), stroke: session.stroke, distance: dist, time: session.duration, date: session.date)
                records.append(rec)
                prHistory.append(PRHistoryEntry(
                    id: UUID(), recordId: rec.id, stroke: session.stroke, distance: dist,
                    previousTime: nil, newTime: session.duration, date: session.date
                ))
            }
        }
        return newPRs
    }

    private func updateGoals(with session: SwimSession) {
        let cal = Calendar.current
        let weekStart = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: Date()))
        for i in goals.indices where !goals[i].isCompleted {
            switch goals[i].goalType {
            case .distanceOnly:
                goals[i].currentDistance += session.distance
                if goals[i].currentDistance >= goals[i].targetDistance { goals[i].isCompleted = true }
            case .sessionsOnly:
                goals[i].currentSessions += 1
                if goals[i].currentSessions >= goals[i].targetSessions { goals[i].isCompleted = true }
            case .combo:
                goals[i].currentDistance += session.distance
                goals[i].currentSessions += 1
                if goals[i].currentDistance >= goals[i].targetDistance &&
                    goals[i].currentSessions >= goals[i].targetSessions { goals[i].isCompleted = true }
            case .weeklySwims:
                if let ws = weekStart, session.date >= ws {
                    let count = sessions.filter { $0.date >= ws }.count
                    goals[i].currentSessions = count
                    if count >= goals[i].weeklySwimTarget { goals[i].isCompleted = true }
                }
            }
        }
    }

    private func refreshAchievements() {
        func unlock(_ id: String) {
            guard let i = achievements.firstIndex(where: { $0.id == id }), achievements[i].unlockedAt == nil else { return }
            achievements[i].unlockedAt = Date()
        }
        if totalDistance >= 10000 { unlock("distance_10k") }
        if totalDistance >= 50000 { unlock("distance_50k") }
        if totalSessions >= 50 { unlock("sessions_50") }
        if sessions.contains(where: { $0.stroke == .butterfly }) { unlock("first_butterfly") }
        if currentStreak >= 7 { unlock("streak_7") }
        if !prHistory.isEmpty || records.count > 0 { unlock("first_pr") }
        if goals.contains(where: \.isCompleted) { unlock("goal_complete") }
    }

    private func avgPace(_ list: [SwimSession]) -> Int {
        guard !list.isEmpty else { return 0 }
        return list.reduce(0) { $0 + $1.pacePer100m } / list.count
    }

    private func formatPace(_ pace: Int) -> String {
        guard pace > 0 else { return "—" }
        return String(format: "%d:%02d /100m", pace / 60, pace % 60)
    }

    // MARK: - Persistence

    private let sessionsKey = "swimsync_sessions"
    private let recordsKey = "swimsync_records"
    private let goalsKey = "swimsync_goals"
    private let prHistoryKey = "swimsync_pr_history"
    private let achievementsKey = "swimsync_achievements"

    func saveAll() {
        encode(sessions, key: sessionsKey)
        encode(records, key: recordsKey)
        encode(goals, key: goalsKey)
        encode(prHistory, key: prHistoryKey)
        encode(achievements, key: achievementsKey)
    }

    func loadFromUserDefaults() {
        loadSettings()
        sessions = decode(key: sessionsKey) ?? []
        records = decode(key: recordsKey) ?? []
        goals = decode(key: goalsKey) ?? []
        prHistory = decode(key: prHistoryKey) ?? []
        if let saved: [Achievement] = decode(key: achievementsKey) {
            achievements = mergeAchievements(saved)
        }
        if sessions.isEmpty { loadDemoData() }
        refreshAchievements()
    }

    func loadSettings() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: AppSettingsKeys.weeklyGoalMeters) != nil {
            weeklyGoalMeters = defaults.integer(forKey: AppSettingsKeys.weeklyGoalMeters)
        }
        if let raw = defaults.string(forKey: AppSettingsKeys.defaultPoolLength),
           let pool = PoolLength(rawValue: raw) {
            defaultPoolLength = pool
        }
        reminderEnabled = defaults.bool(forKey: AppSettingsKeys.reminderEnabled)
        if defaults.object(forKey: AppSettingsKeys.reminderHour) != nil {
            reminderHour = defaults.integer(forKey: AppSettingsKeys.reminderHour)
        }
        if defaults.object(forKey: AppSettingsKeys.reminderMinute) != nil {
            reminderMinute = defaults.integer(forKey: AppSettingsKeys.reminderMinute)
        }
    }

    func saveSettings() {
        let d = UserDefaults.standard
        d.set(weeklyGoalMeters, forKey: AppSettingsKeys.weeklyGoalMeters)
        d.set(defaultPoolLength.rawValue, forKey: AppSettingsKeys.defaultPoolLength)
        d.set(reminderEnabled, forKey: AppSettingsKeys.reminderEnabled)
        d.set(reminderHour, forKey: AppSettingsKeys.reminderHour)
        d.set(reminderMinute, forKey: AppSettingsKeys.reminderMinute)
    }

    private func mergeAchievements(_ saved: [Achievement]) -> [Achievement] {
        Achievement.catalog.map { catalog in
            saved.first(where: { $0.id == catalog.id }) ?? catalog
        }
    }

    private func encode<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }

    private func decode<T: Decodable>(key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private func loadDemoData() {
        let session = SwimSession(
            date: Date().addingTimeInterval(-86400 * 2),
            stroke: .freestyle,
            distance: 1500,
            duration: 1860,
            poolLength: .olympic,
            avgHeartRate: 145,
            calories: 450,
            feeling: .good,
            rpe: 5,
            notes: "#endurance Solid aerobic set",
            tags: ["endurance"],
            isFavorite: true
        )
        sessions = [session]
        goals = [SwimGoal(
            title: "10 km this month",
            goalType: .combo,
            targetDistance: 10000,
            currentDistance: 1500,
            targetSessions: 10,
            currentSessions: 1,
            deadline: Date().addingTimeInterval(86400 * 30)
        )]
        saveAll()
    }
}
