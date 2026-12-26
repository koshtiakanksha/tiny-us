//
//  TinyUsWidget.swift
//  TinyUs Widget
//
//  Puts her on the watch face. Tapping a widget opens its app by itself, so
//  there is no code for that.
//

import SwiftUI
import WidgetKit

/// What the watch face shows at one moment.
struct FaceEntry: TimelineEntry {
    let date = Date.now
    let activity: Activity
    var usesStickers = false

    static var now: FaceEntry {
        let store = ActivityStore()
        return FaceEntry(activity: store.load(), usesStickers: store.usesStickers)
    }
}

/// The system asks this for the pictures to show.
struct FaceProvider: TimelineProvider {
    func placeholder(in context: Context) -> FaceEntry {
        FaceEntry(activity: .resting)
    }

    func getSnapshot(in context: Context, completion: @escaping (FaceEntry) -> Void) {
        completion(.now)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FaceEntry>) -> Void) {
        // One picture, kept until the app says that something changed.
        completion(Timeline(entries: [.now], policy: .never))
    }
}

struct FaceWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: FaceEntry

    var body: some View {
        FaceView(activity: entry.activity, usesStickers: entry.usesStickers, isWide: family == .accessoryRectangular)
            .containerBackground(.clear, for: .widget)
    }
}

@main
struct TinyUsWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: FaceView.kind, provider: FaceProvider()) { entry in
            FaceWidgetView(entry: entry)
        }
        .configurationDisplayName("Tiny Us")
        .description("Her, and what she's doing.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular])
    }
}
