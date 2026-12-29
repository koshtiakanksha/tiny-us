//
//  PhoneLink.swift
//  TinyUs Watch App
//
//  Listens to the iPhone, also when the app is closed: then the watch wakes it
//  for a moment, and the watch face gets a new plan.
//

import Observation
import WatchConnectivity
import WidgetKit

@Observable
final class PhoneLink: NSObject, WCSessionDelegate {
    static let shared = PhoneLink()

    private(set) var news = PhoneNews.load(from: ActivityStore.shared)

    func start() {
        #if DEBUG
        // The simulators can't talk to each other, so a test can bring the news.
        if WCSession.default.delegate == nil, let test = UserDefaults.standard.string(forKey: "testNews") {
            // Kept in memory only, so it is gone at the next start. A look is saved.
            news = PhoneNews(scrollingSince: test.contains("scrolling") ? .now : nil, hasHeadphones: test.contains("headphones"), sent: .now)
            if test.contains("male") { keep(test.contains("female") ? .female : .male) }
        }
        #endif
        guard WCSession.isSupported(), WCSession.default.delegate == nil else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    /// The watch woke the app because there is news. Stay up until it is in.
    func catchUp() async {
        start()
        for _ in 0..<40 {
            try? await Task.sleep(for: .milliseconds(200))
            if WCSession.default.activationState == .activated, !WCSession.default.hasContentPending { break }
        }
        // The last piece may still be on its way to the main thread.
        try? await Task.sleep(for: .milliseconds(300))
    }

    // These are called on a background thread, so they hop to the main one.
    nonisolated func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {
        hear(session.receivedApplicationContext, by: "start")
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext context: [String: Any]) {
        hear(context, by: "context")
    }

    /// The faster kind, only for the watch face. Up to 50 a day.
    nonisolated func session(_ session: WCSession, didReceiveUserInfo info: [String: Any]) {
        hear(info, by: "face")
    }

    /// The fastest, but only while the app is open.
    nonisolated func session(_ session: WCSession, didReceiveMessage message: [String: Any]) {
        hear(message, by: "message")
    }

    nonisolated private func hear(_ message: [String: Any], by way: String) {
        guard let news = PhoneNews(message) else { return }
        #if DEBUG
        print("From the iPhone, by \(way): scrolling \(news.scrollingSince != nil), headphones \(news.hasHeadphones)")
        #endif
        Task { @MainActor in self.hear(news) }
    }

    private func hear(_ news: PhoneNews) {
        // Old news can come in late.
        guard news.sent > self.news?.sent ?? .distantPast else { return }
        // The look and the day come first, because the news makes the screen look again.
        if let look = news.look { keep(look) }
        news.day?.save(to: ActivityStore.shared)
        self.news = news
        news.save(to: ActivityStore.shared)
        WidgetCenter.shared.reloadTimelines(ofKind: FaceView.kind)
    }

    private func keep(_ look: AvatarLook) {
        let store = ActivityStore.shared
        guard look != AvatarLook.load(from: store) else { return }
        look.save(to: store)
        // You just made an avatar, so show that and not the stickers.
        store.set(false, forKey: ActivityStore.stickersKey)
    }
}
