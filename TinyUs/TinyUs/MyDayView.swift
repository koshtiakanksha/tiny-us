//
//  MyDayView.swift
//  TinyUs (iPhone)
//
//  Your usual times, and what's in your calendar. On top she does what she
//  would be doing right now.
//

import SwiftUI

struct MyDayView: View {
    let look: AvatarLook
    private let keeper = DayKeeper.shared
    private let link = WatchLink.shared
    @State private var showsSetup = false
    @State private var showsCalendars = false
    @Environment(\.openURL) private var openURL

    private var day: MyDay { keeper.day }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                TimelineView(.everyMinute) { _ in now }
                calendar
                usualDay
                Button { showsSetup = true } label: { goOn("Scrolling and headphones") }
                    .buttonStyle(.plain)
            }
            .padding(20)
        }
        .background(Color.night)
        .sheet(isPresented: $showsSetup) { SetupView(look: look) }
        .sheet(isPresented: $showsCalendars) { CalendarsView() }
    }

    private var now: some View {
        let activity = day.activity(at: .now, phone: link.news)
        let page = AvatarCharacter(look: look, drink: day.drink).book(for: activity).still
        return VStack(spacing: 10) {
            PageView(page: page)
                .environment(\.wearsHeadphones, link.news.hasHeadphones)
                .frame(width: 170, height: 170)
                .inBubble()
            Text("Now: \(activity == .drinking ? day.drink.rawValue : activity.rawValue)")
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    // MARK: Calendar

    @ViewBuilder private var calendar: some View {
        switch keeper.access {
        case .notAsked:
            section("Calendar") {
                Button { Task { await keeper.askForCalendar() } } label: { goOn("Use my calendar") }
                    .buttonStyle(.plain)
                note("Your avatar goes to class and to meetings when you do. Titles, places and people stay on this iPhone.")
            }
        case .refused:
            section("Calendar") {
                Button { openURL(URL(string: UIApplication.openSettingsURLString)!) } label: { goOn("Allow in Settings") }
                    .buttonStyle(.plain)
                note("TinyUs can't see your calendar. Choose Full Access there.")
            }
        case .allowed:
            section("Coming up") {
                let next = keeper.items.filter { $0.end > .now }.prefix(5)
                if next.isEmpty { note("Nothing in the next days.") }
                ForEach(next) { event($0) }
                if !next.isEmpty { note("Is a guess wrong? Tap it. It's remembered for every event with that name.") }
                Button { showsCalendars = true } label: { goOn("Calendars and accounts") }
                    .buttonStyle(.plain)
            }
        }
    }

    private func event(_ item: DayKeeper.Item) -> some View {
        row {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title.isEmpty ? "No title" : item.title).lineLimit(1)
                Text(when(item))
                    .font(.system(.footnote, design: .rounded))
                    .foregroundStyle(Color.quietText)
            }
            Spacer()
            // A menu with one tick, and the word you picked as its button.
            Picker(item.title, selection: Binding { item.kind } set: { keeper.fix(item, to: $0) }) {
                ForEach(EventKind.allCases, id: \.self) { Text($0.name) }
            }
            .labelsHidden()
        }
    }

    private func when(_ item: DayKeeper.Item) -> String {
        let calendar = Calendar.current
        let time = item.start.formatted(date: .omitted, time: .shortened)
        if calendar.isDateInToday(item.start) { return "Today, \(time)" }
        if calendar.isDateInTomorrow(item.start) { return "Tomorrow, \(time)" }
        return "\(item.start.formatted(.dateTime.weekday(.wide))), \(time)"
    }

    // MARK: Your usual day

    private var usualDay: some View {
        section("Usual day") {
            time("Get up", \.wake)
            row {
                Text("Morning drink")
                Spacer()
                Picker("Morning drink", selection: bind(\.drink)) {
                    ForEach(Drink.allCases, id: \.self) { Text($0.rawValue.capitalized) }
                }
                .labelsHidden()
            }
            time("Lunch", \.lunch)
            time("Go to bed", \.sleep)
            row { Toggle("Work or study hours", isOn: bind(\.works)).tint(Color(hex: 0x8a7ba0)) }
            if day.works {
                days
                time("Start", \.workStart)
                time("Finish", \.workEnd)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: day.works)
    }

    private var days: some View {
        let names = Calendar.current.shortWeekdaySymbols, first = Calendar.current.firstWeekday
        return HStack(spacing: 6) {
            ForEach(0..<7, id: \.self) { i in
                let weekday = (first - 1 + i) % 7 + 1, isOn = day.workDays.contains(weekday)
                Button {
                    keeper.change { if isOn { $0.workDays.remove(weekday) } else { $0.workDays.insert(weekday) } }
                } label: {
                    Text(names[weekday - 1])
                        .font(.system(.footnote, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity, minHeight: 44)
                        .background(isOn ? Color.chosen : .choice, in: .rect(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
    }

    private func time(_ title: String, _ part: WritableKeyPath<MyDay, Int>) -> some View {
        row {
            // The picker wants a date, we keep minutes after midnight.
            DatePicker(title, selection: Binding {
                Calendar.current.date(bySettingHour: day[keyPath: part] / 60, minute: day[keyPath: part] % 60, second: 0, of: .now) ?? .now
            } set: { date in
                let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                keeper.change { $0[keyPath: part] = (parts.hour ?? 0) * 60 + (parts.minute ?? 0) }
            }, displayedComponents: .hourAndMinute)
        }
    }

    private func bind<Value>(_ part: WritableKeyPath<MyDay, Value>) -> Binding<Value> {
        Binding { day[keyPath: part] } set: { new in keeper.change { $0[keyPath: part] = new } }
    }
}

// MARK: - Small pieces

private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
    VStack(alignment: .leading, spacing: 8) {
        Text(title)
            .font(.system(.subheadline, design: .rounded))
            .foregroundStyle(Color.quietText)
            .accessibilityAddTraits(.isHeader)
        content()
    }
}

private func row(@ViewBuilder content: () -> some View) -> some View {
    HStack { content() }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(minHeight: 52)
        .background(Color.choice, in: .rect(cornerRadius: 16))
}

/// A row that opens something.
private func goOn(_ title: String) -> some View {
    row {
        Text(title)
        Spacer()
        Image(systemName: "chevron.right").foregroundStyle(Color.quietText).accessibilityHidden(true)
    }
    .contentShape(.rect)
}

private func note(_ text: String) -> some View {
    Text(text)
        .font(.system(.footnote, design: .rounded))
        .foregroundStyle(Color.quietText)
        .padding(.horizontal, 4)
}

/// Which calendars count, sorted by account.
struct CalendarsView: View {
    private let keeper = DayKeeper.shared
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 26) {
                    ForEach(keeper.accounts) { account in
                        section(account.name) {
                            ForEach(account.calendars) { entry in
                                row {
                                    Circle().fill(entry.colour).frame(width: 10, height: 10).accessibilityHidden(true)
                                    Toggle(entry.name, isOn: Binding { entry.isOn } set: { keeper.turn(entry, on: $0) })
                                        .tint(Color(hex: 0x8a7ba0))
                                }
                            }
                        }
                    }
                    NavigationLink { AddCalendarView() } label: { goOn("Add Google or Outlook") }
                        .buttonStyle(.plain)
                }
                .padding(20)
            }
            .background(Color.night)
            .navigationTitle("Calendars")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .font(.system(.body, design: .rounded))
        .foregroundStyle(Color.words)
        .tint(Color.softText)
        .preferredColorScheme(.dark)
    }
}

#Preview {
    MyDayView(look: .female)
}
