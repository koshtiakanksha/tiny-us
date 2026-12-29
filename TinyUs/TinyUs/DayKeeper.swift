//
//  DayKeeper.swift
//  TinyUs (iPhone)
//
//  Your timings and your calendar. It reads the calendar with Apple's EventKit,
//  which has every account you added to the iPhone: iCloud, Google, Outlook.
//  Titles never leave this file, except to your own screen.
//

import BackgroundTasks
import EventKit
import Observation
import SwiftUI

@Observable
final class DayKeeper {
    static let shared = DayKeeper()

    enum Access { case notAsked, allowed, refused }

    /// Something from your calendar, for the list on the iPhone.
    struct Item: Identifiable, Equatable {
        let id: String
        let title: String
        let start: Date
        let end: Date
        let kind: EventKind
        let colour: Color
    }
    /// One row with one switch. A calendar added by link has a row of its own.
    struct Account: Identifiable {
        let id: String
        let name: String
        let calendars: [Entry]
        /// What it has for the next 7 days.
        let events: Int
        let wholeDays: Int

        var isOn: Bool { calendars.contains(where: \.isOn) }
        var summary: String {
            if events > 0 { return events == 1 ? "1 event this week" : "\(events) events this week" }
            return wholeDays > 0 ? "Only whole-day events this week" : "Nothing this week"
        }
    }
    struct Entry: Identifiable {
        let id: String
        let name: String
        let colour: Color
        let isOn: Bool
    }

    private(set) var day: MyDay
    private(set) var items: [Item] = []
    private(set) var accounts: [Account] = []
    private(set) var access = Access.notAsked

    /// Your corrections, by title: fix a class once and it is right every week.
    private var fixes: [String: EventKind]
    /// Only the calendars you switched yourself. The rest are on.
    private var switched: [String: Bool]

    private let calendars = EKEventStore()
    private let defaults = UserDefaults.standard
    private let link = WatchLink.shared

    private init() {
        day = .load(from: .standard)
        fixes = Self.read("eventFixes") ?? [:]
        switched = Self.read("calendarChoices") ?? [:]
        // The calendar changed, also when another app did it.
        NotificationCenter.default.addObserver(forName: .EKEventStoreChanged, object: calendars, queue: .main) { _ in
            MainActor.assumeIsolated { DayKeeper.shared.refresh() }
        }
    }

    private static func read<T: Decodable>(_ key: String) -> T? {
        UserDefaults.standard.data(forKey: key).flatMap { try? JSONDecoder().decode(T.self, from: $0) }
    }
    private func write(_ value: some Encodable, _ key: String) {
        defaults.set(try? JSONEncoder().encode(value), forKey: key)
    }

    // MARK: What you can change

    func change(_ edit: (inout MyDay) -> Void) {
        var new = day
        edit(&new)
        guard new != day else { return }
        day = new
        day.save(to: defaults)
        link.change { $0.day = day }
    }

    func fix(_ item: Item, to kind: EventKind) {
        fixes[Self.name(item.title)] = kind
        write(fixes, "eventFixes")
        refresh()
    }

    func turn(_ entries: [Entry], on: Bool) {
        for entry in entries { switched[entry.id] = on }
        write(switched, "calendarChoices")
        refresh()
    }

    /// iOS shows its question only the first time.
    func askForCalendar() async {
        _ = try? await calendars.requestFullAccessToEvents()
        refresh()
    }

    // MARK: Reading the calendar

    /// Looks again from the start, and asks iOS to fetch what is new from Google
    /// and Outlook. That takes a moment, and then the calendar says it changed.
    func fetch() {
        if access == .allowed {
            calendars.reset()
            calendars.refreshSourcesIfNecessary()
        }
        refresh()
    }

    func refresh() {
        access = switch EKEventStore.authorizationStatus(for: .event) {
        case .fullAccess: .allowed
        case .notDetermined: .notAsked
        default: .refused
        }
        guard access == .allowed else {
            items = []
            accounts = []
            return change { $0.events = [] }
        }

        let all = calendars.calendars(for: .event).filter(isUseful)
        let today = Calendar.current.startOfDay(for: .now)
        // An empty list would mean "all calendars" to EventKit, so stop here.
        let found = all.isEmpty ? [] : calendars.events(matching:
            calendars.predicateForEvents(withStart: today, end: today + 8 * 86_400, calendars: all))
        accounts = sorted(all, with: found)

        let on = Set(all.filter(isOn).map(\.calendarIdentifier))
        items = found.filter { on.contains($0.calendar.calendarIdentifier) && isReal($0) }.map { event in
            let title = event.title ?? ""
            let others = event.attendees?.contains { !$0.isCurrentUser } ?? false
            return Item(
                id: "\(event.eventIdentifier ?? title) \(event.startDate.timeIntervalSince1970)",
                title: title, start: event.startDate, end: event.endDate,
                kind: fixes[Self.name(title)] ?? .guess(title: title, hasGuests: others),
                colour: Color(cgColor: event.calendar.cgColor)
            )
        }.sorted { $0.start < $1.start }

        // Only times and kinds. Not the title, not the place, not the people.
        change {
            $0.events = items.filter { $0.kind != .nothing }.prefix(MyDay.mostEvents).map { DayEvent(start: $0.start, end: $0.end, kind: $0.kind) }
        }
    }

    private func isOn(_ calendar: EKCalendar) -> Bool { switched[calendar.calendarIdentifier] ?? true }

    /// Birthdays and holidays last all day, so they never change what you do.
    /// They would only make the list longer.
    private func isUseful(_ calendar: EKCalendar) -> Bool {
        guard calendar.type != .birthday else { return false }
        guard calendar.type == .subscription else { return true }
        let year = calendars.events(matching: calendars.predicateForEvents(withStart: .now, end: .now + 365 * 86_400, calendars: [calendar]))
        return year.isEmpty || year.contains { !$0.isAllDay }
    }

    private func sorted(_ all: [EKCalendar], with events: [EKEvent]) -> [Account] {
        let groups = Dictionary(grouping: all) {
            $0.type == .subscription ? $0.calendarIdentifier : $0.source?.sourceIdentifier ?? ""
        }
        return groups.map { id, list in
            let ids = Set(list.map(\.calendarIdentifier))
            let mine = events.filter { ids.contains($0.calendar.calendarIdentifier) }
            return Account(
                id: id, name: (list[0].type == .subscription ? list[0].title : list[0].source?.title) ?? "Other",
                calendars: list.map {
                    Entry(id: $0.calendarIdentifier, name: $0.title, colour: Color(cgColor: $0.cgColor), isOn: isOn($0))
                }.sorted { $0.name.localizedCompare($1.name) == .orderedAscending },
                events: mine.filter { isReal($0) && $0.endDate > .now }.count,
                wholeDays: mine.filter(\.isAllDay).count
            )
        }.sorted { $0.name.localizedCompare($1.name) == .orderedAscending }
    }

    /// Something you really go to, at a real time.
    private func isReal(_ event: EKEvent) -> Bool {
        guard !event.isAllDay, event.status != .canceled, event.endDate > event.startDate,
              event.endDate.timeIntervalSince(event.startDate) <= 12 * 3600 else { return false }
        return event.attendees?.first { $0.isCurrentUser }?.participantStatus != .declined
    }

    private static func name(_ title: String) -> String {
        title.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: While the app is closed

    static let refreshTask = "com.akankshakoshti.TinyUs.refresh"

    /// Asks iOS to wake the app now and then. iOS decides when. The watch has a
    /// whole week, so a late one hardly matters.
    func askForRefresh() {
        guard access == .allowed else { return }
        let request = BGAppRefreshTaskRequest(identifier: Self.refreshTask)
        request.earliestBeginDate = .now + 2 * 3600
        try? BGTaskScheduler.shared.submit(request)
    }

    func refreshInBackground() async {
        let old = day
        refresh()
        askForRefresh()
        if day != old { await link.sendNow() }
    }

    #if DEBUG && targetEnvironment(simulator)
    /// Puts a few events in the simulator's own calendar, to try everything.
    func addTestEvents() async {
        guard (try? await calendars.requestFullAccessToEvents()) == true else { return }
        let today = Calendar.current.startOfDay(for: .now)
        let old = calendars.predicateForEvents(withStart: today - 86_400, end: today + 9 * 86_400, calendars: nil)
        for event in calendars.events(matching: old) { try? calendars.remove(event, span: .thisEvent) }
        func add(_ title: String, _ minutes: Double, _ length: Double, allDay: Bool = false) {
            let event = EKEvent(eventStore: calendars)
            event.title = title
            event.startDate = .now + minutes * 60
            event.endDate = .now + (minutes + length) * 60
            event.isAllDay = allDay
            event.calendar = calendars.defaultCalendarForNewEvents
            try? calendars.save(event, span: .thisEvent)
        }
        add("CSE 142", 5, 50)
        add("Lunch with Sam", 90, 45)
        add("Pottery", 180, 60)
        add("Trip", 0, 60, allDay: true)
        fixes = [:]
        switched = [:]
        refresh()
    }
    #endif
}
