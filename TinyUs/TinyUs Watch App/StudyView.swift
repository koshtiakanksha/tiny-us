//
//  StudyView.swift
//  TinyUs Watch App
//
//  She studies with you, quietly. Very little on screen.
//

import SwiftUI

struct StudyView: View {
    let timer: StudyTimer
    let player: Player
    /// False when the wrist is down.
    let isAwake: Bool

    var body: some View {
        ZStack {
            // Wrist down: nobody else should see any of this.
            if isAwake {
                switch timer.phase {
                case .idle: EmptyView()
                case .running(let session): studying(session)
                case .finished(let kindLine): finished(kindLine)
                }
            }
        }
        .task(id: isAwake) {
            // Her pencil moves now and then, not all the time.
            while isAwake, !Task.isCancelled {
                if case .running = timer.phase { player.playActivity() }
                try? await Task.sleep(for: .seconds(20))
            }
        }
    }

    private func studying(_ session: StudySession) -> some View {
        TimelineView(.periodic(from: session.start, by: 5)) { time in
            ZStack {
                edge(session.progress(at: time.date))
                her(bottom: 34)
                Button {
                    withAnimation(.easeInOut(duration: 0.5)) { timer.stopEarly() }
                } label: {
                    Text("I'm done")
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.softText)
                        .frame(width: 96, height: 32)
                        .background(Color.night, in: Capsule())
                        // Easier to hit than it looks.
                        .frame(width: 130, height: 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 6)
                .ignoresSafeArea(edges: .bottom)
            }
            .overlay(alignment: .topLeading) {
                Text("\(session.minutesLeft(at: time.date)) min left")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.softText)
                    .fixedSize()
                    .offset(x: 22, y: -26)
            }
        }
    }

    private func finished(_ kindLine: String) -> some View {
        ZStack {
            edge(0)
            her(bottom: 46)
            Text(kindLine)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.softText)
                .padding(.horizontal, 12)
                .padding(.vertical, 3)
                .background(Color.night.opacity(0.9), in: RoundedRectangle(cornerRadius: 16))
                .frame(maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 12)
                .ignoresSafeArea(edges: .bottom)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: close)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(kindLine.replacingOccurrences(of: "\n", with: " "))
        .accessibilityHint("Goes back.")
        .task {
            // Only counts while it is on screen, so it is always seen.
            guard (try? await Task.sleep(for: .seconds(10))) != nil else { return }
            close()
        }
    }

    private func edge(_ share: Double) -> some View {
        ZStack {
            Color.night
            EdgeFill(share: 1)
                .stroke(Color.softText.opacity(0.12), lineWidth: 5)
            EdgeFill(share: share)
                .stroke(Color.softText.opacity(0.55), style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .opacity(share > 0 ? 1 : 0)
                .animation(.linear(duration: 5), value: share)
        }
        .ignoresSafeArea()
        .accessibilityHidden(true)
    }

    private func her(bottom: Double) -> some View {
        BubbleView(page: player.page, still: player.stillPage, isPlaying: player.isPlaying)
            .padding(.horizontal, 14)
            .padding(.bottom, bottom)
            .ignoresSafeArea(edges: .bottom)
    }

    private func close() {
        withAnimation(.easeInOut(duration: 0.5)) { timer.close() }
    }
}
