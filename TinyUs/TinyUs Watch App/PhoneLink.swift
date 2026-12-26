//
//  PhoneLink.swift
//  TinyUs Watch App
//
//  Listens to the iPhone. The last news also arrives if the app was closed.
//

import Observation
import WatchConnectivity

@Observable
final class PhoneLink: NSObject, WCSessionDelegate {
    private(set) var news: PhoneNews?

    func start() {
        guard WCSession.isSupported(), WCSession.default.delegate == nil else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    // These two are called on a background thread, so they hop to the main one.
    nonisolated func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {
        hear(session.receivedApplicationContext)
    }

    nonisolated func session(_ session: WCSession, didReceiveApplicationContext context: [String: Any]) {
        hear(context)
    }

    nonisolated private func hear(_ message: [String: Any]) {
        guard let news = PhoneNews(message) else { return }
        #if DEBUG
        print("From the iPhone: scrolling \(news.isScrolling)")
        #endif
        Task { @MainActor in
            // Old news can come in late.
            if news.sent >= self.news?.sent ?? .distantPast { self.news = news }
        }
    }
}
