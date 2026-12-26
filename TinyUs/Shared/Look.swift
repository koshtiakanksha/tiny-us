//
//  Look.swift
//  Shared by the watch app and the watch face widget
//
//  The app's colours, in one place.
//

import SwiftUI

extension Color {
    /// The dark background.
    static let night = Color(hex: 0x1d191b)
    /// The inside of her bubble: a muted lavender from the prototype.
    static let bubble = Color(hex: 0x2c2c43)
    /// Small words.
    static let softText = Color(hex: 0xc9b1a7)

    /// Lets us write colours the way the web does, such as 0x1d191b.
    init(hex: Int) {
        self.init(
            red: Double(hex >> 16 & 0xff) / 255,
            green: Double(hex >> 8 & 0xff) / 255,
            blue: Double(hex & 0xff) / 255
        )
    }
}
