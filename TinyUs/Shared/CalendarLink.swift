//
//  CalendarLink.swift
//  Shared, so the tests can check it. Only the iPhone app uses it.
//
//  Outlook and Google can give a calendar a web link. With "webcal" in front,
//  iOS offers to add it to the Calendar app, and EventKit sees it from then on.
//

import Foundation

nonisolated enum CalendarLink {
    /// Nil when the text can't be a calendar link.
    static func read(_ text: String) -> URL? {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard var parts = URLComponents(string: text), let scheme = parts.scheme?.lowercased(),
              ["https", "webcal", "webcals"].contains(scheme), parts.host?.contains(".") == true,
              // Outlook gives two links. The one ending in html is only a web page.
              !parts.path.lowercased().hasSuffix(".html"), parts.path.count > 1 else { return nil }
        parts.scheme = "webcal"
        return parts.url
    }
}
