//
//  WatchLink.swift
//  TinyUs (iPhone)
//
//  Tells the watch that you picked up your phone, or put it down.
//

import Observation
import WatchConnectivity

@Observable
final class WatchLink: NSObject, WCSessionDelegate {
    static let shared = WatchLink()

    enum State { case connecting, ready, noWatchApp }
    private(set) var state = State.connecting
    private(set) var isScrolling = false

    @ObservationIgnored private var lastPickUp = Date.distantPast

    func start() {
        guard WCSession.isSupported(), WCSession.default.delegate == nil else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    func pickUp() async {
        lastPickUp = .now
        await send(true)
    }

    func putDown() async {
        // Going from Instagram to YouTube closes one and opens the other, in any
        // order. So wait a moment, and stay on the phone if one was just opened.
        let asked = Date.now
        try? await Task.sleep(for: .seconds(1.5))
        guard lastPickUp < asked - 1 else { return }
        await send(false)
    }

    private func send(_ isScrolling: Bool) async {
        start()
        // Shortcuts can start the app from nothing, and the link takes a moment.
        for _ in 0..<50 where WCSession.default.activationState != .activated {
            try? await Task.sleep(for: .milliseconds(100))
        }
        guard WCSession.default.activationState == .activated else { return }
        self.isScrolling = isScrolling
        // If this fails, she just carries on with her day. No error is shown.
        try? WCSession.default.updateApplicationContext(PhoneNews(isScrolling: isScrolling).message)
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
        Task { @MainActor in state = isReady ? .ready : .noWatchApp }
    }
}
