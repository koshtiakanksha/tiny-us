//
//  TinyUsWidget.swift
//  TinyUs Widget
//
//  Puts her on the watch face. Tapping a widget opens its app by itself, so
//  there is no code for that.
//

import SwiftUI
import WidgetKit

/// What the watch face shows from one moment on.
struct FaceEntry: TimelineEntry {
    let date: Date
    let scene: FaceScene
}

/// The system asks this for the pictures to show.
struct FaceProvider: TimelineProvider {
    func placeholder(in context: Context) -> FaceEntry {
        FaceEntry(date: .now, scene: FaceScene(activity: .resting))
    }

    func getSnapshot(in context: Context, completion: @escaping (FaceEntry) -> Void) {
        completion(entries(of: .current())[0])
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<FaceEntry>) -> Void) {
        let plan = FacePlan.current()
        Diary.note("plan of \(plan.steps.count), first \(plan.steps[0].scene.activity.rawValue)", as: "face")
        // The app also asks for a new plan as soon as something changes.
        completion(Timeline(entries: entries(of: plan), policy: .after(plan.end)))
    }

    private func entries(of plan: FacePlan) -> [FaceEntry] {
        plan.steps.map { FaceEntry(date: $0.start, scene: $0.scene) }
    }
}

struct FaceWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: FaceEntry

    var body: some View {
        FaceView(scene: entry.scene, isWide: family == .accessoryRectangular)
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
