//
//  ContentView.swift
//  TinyUs Watch App
//
//  Created by akoshti on 12/25/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            Color.night
                .ignoresSafeArea()
            BubbleView(picture: "Stickers/did-it-0")
                .padding(4)
                .ignoresSafeArea(edges: .bottom)
        }
    }
}

#Preview {
    ContentView()
}
