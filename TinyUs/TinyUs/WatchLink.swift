//
//  WatchLink.swift
//  TinyUs (iPhone)
//
//  Tells the watch when you pick up your phone, when you wear headphones, what
//  your avatar looks like, and your day.
//

import Observation
import WatchConnectivity

@Observable
final class WatchLink: NSObject, WCSessionDelegate {
    static let shared = WatchLink()

    enum State { case connecting, ready, noWatchApp }
    private(set) var state = State.connecting

    /// Kept on the iPhone too, because Shortcuts often starts the app from nothing.
    private(set) var news = WatchLink.saved() {
        didSet { UserDefaults.standard.set(try? JSONEncoder().encode(news), forKey: Self.key) }
    }
    private static let key = "news"
    /// The last message didn't leave, so it goes as soon as the watch is there.
    private var isUnsent = UserDefaults.standard.bool(forKey: "isUnsent") {
        didSet { UserDefaults.standard.set(isUnsent, forKey: "isUnsent") }
    }

    private static func saved() -> PhoneNews {
        UserDefaults.standard.data(forKey: key).flatMap { try? JSONDecoder().decode(PhoneNews.self, from: $0) } ?? PhoneNews()
    }

    func start() {
        guard WCSession.isSupported(), WCSession.default.delegate == nil else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func pickUp() async {
        // From one app straight to the next: she is scrolling already, so the
        // watch face has nothing new to show.
        let isNew = !news.isScrolling(at: .now)
        news.scrollingSince = .now
        await send(toFace: isNew)
    }

    func putDown() async {
        // Going from Instagram to YouTube closes one and opens the other, in any
        // order. So wait a moment, and stay on the phone if one was just opened.
        let asked = Date.now
        try? await Task.sleep(for: .seconds(1.5))
        guard let since = news.scrollingSince, since < asked - 1 else { return }
        news.scrollingSince = nil
        await send(toFace: true)
    }

    func wear(headphones: Bool) async {
        let isNew = news.hasHeadphones != headphones
        news.hasHeadphones = headphones
        await send(toFace: isNew)
    }

    // MARK: The avatar and your day

    /// Some of the 50 watch face updates a day stay free for scrolling.
    private static let keptForScrolling = 20
    @ObservationIgnored private var sending: Task<Void, Never>?

    /// The app on the watch changes when you stop tapping for a moment. The
    /// watch face waits a little longer, because it has fewer updates.
    func change(_ edit: (inout PhoneNews) -> Void) {
        edit(&news)
        isUnsent = true
        sending?.cancel()
        sending = Task {
            guard (try? await Task.sleep(for: .seconds(1))) != nil else { return }
            await send(toFace: false)
            guard (try? await Task.sleep(for: .seconds(5))) != nil else { return }
            sending = nil
            await sendToFace()
        }
    }

    /// You left the app, so don't wait any longer.
    func finish() {
        if sending != nil { Task { await sendNow() } }
    }

    func sendNow() async {
        sending?.cancel()
        sending = nil
        await sendToFace()
    }

    private func sendToFace() async {
        await send(toFace: WCSession.default.remainingComplicationUserInfoTransfers > Self.keptForScrolling)
    }

    /// Always sends everything, because the watch only keeps the last message.
    private func send(toFace: Bool) async {
        start()
        // Shortcuts can start the app from nothing, and the link takes a moment.
        for _ in 0..<50 where WCSession.default.activationState != .activated {
            try? await Task.sleep(for: .milliseconds(100))
        }
        guard WCSession.default.activationState == .activated else { return }
        news.sent = .now
        // If this fails, she just carries on with her day. No error is shown.
        let session = WCSession.default
        do {
            try session.updateApplicationContext(news.message)
            isUnsent = false
        } catch {
            isUnsent = true
        }
        // If the app is open on the watch, this one is there at once.
        if session.isReachable { session.sendMessage(news.message, replyHandler: nil) }
        // This one wakes the watch to change the watch face. 50 a day at most.
        if toFace, session.isComplicationEnabled, session.remainingComplicationUserInfoTransfers > 0 {
            session.transferCurrentComplicationUserInfo(news.message)
        }
    }

    // Called on a background thread.
    nonisolated func session(_ session: WCSession, activationDidCompleteWith state: WCSessionActivationState, error: Error?) {
        check(session)
    }
    nonisolated func sessionWatchStateDidChange(_ session: WCSession) { check(session) }
    nonisolated func sessionDidBecomeInactive(_ session: WCSession) {}
    /// Another watch was put on.
    nonisolated func sessionDidDeactivate(_ session: WCSession) { session.activate() }

    nonisolated private func check(_ session: WCSession) {
        let isReady = session.isPaired && session.isWatchAppInstalled
        Task { @MainActor in
            state = isReady ? .ready : .noWatchApp
            if isReady, isUnsent { await send(toFace: true) }
        }
    }
}
