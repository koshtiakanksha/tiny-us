//
//  ContentView.swift
//  TinyUs (iPhone)
//
//  Nearly empty on purpose. The avatar maker goes here in Stage 6.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        ZStack {
            Color(red: 0x1d / 255, green: 0x19 / 255, blue: 0x1b / 255)
                .ignoresSafeArea()
            Text("Tiny Us lives on your watch.")
                .foregroundStyle(Color(white: 0.75))
        }
    }
}

#Preview {
    ContentView()
}
