//
//  ContentView.swift
//  TinyUs (iPhone)
//
//  Two pages: what you look like, and what your day looks like.
//

import SwiftUI

struct ContentView: View {
    @State private var maker = Maker()
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView {
            Tab("Avatar", systemImage: "face.smiling") { MakerView(maker: maker) }
            Tab("My day", systemImage: "sun.max") { MyDayView(look: maker.look) }
        }
        .font(.system(.body, design: .rounded))
        .foregroundStyle(Color.words)
        .tint(Color.softText)
        .preferredColorScheme(.dark)
        .onChange(of: scenePhase) {
            switch scenePhase {
            case .active: DayKeeper.shared.refresh()
            case .background:
                WatchLink.shared.finish()
                DayKeeper.shared.askForRefresh()
            default: break
            }
        }
    }
}

#Preview {
    ContentView()
}
