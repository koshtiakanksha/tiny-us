//
//  TinyCharacter.swift
//  Shared by the watch app and the watch face widget
//
//  A character is anything that can give a flip book for an activity or a mood.
//  Stickers are the first kind, avatars are the second.
//

/// One page of a flip book: what to draw at one moment.
enum Page: Equatable {
    /// A picture from Assets, by name.
    case sticker(String)
    /// The same, sitting at the study desk. The step moves the pencil.
    case stickerAtDesk(String, step: Int)
    /// An avatar. It moves by itself, so it needs no numbered pictures.
    case avatar(AvatarLook, AvatarPose)
    case avatarAtDesk(AvatarLook, step: Int)
}

struct FlipBook {
    /// The pages to play. Empty means she simply stays still.
    var pages: [Page]
    var times = 2
    /// What she looks like afterwards.
    var still: Page
    /// The single page to show instead, when Reduce Motion is on.
    var onlyPage: Page
}

protocol TinyCharacter {
    func book(for activity: Activity) -> FlipBook
    func book(for mood: Mood) -> FlipBook
    /// A little moment, when nothing else is going on.
    func book(for moment: Moment) -> FlipBook
}

struct StickerCharacter: TinyCharacter {
    static let resting = Mood.rest.picture(8)

    /// With headphones on she stays on one picture, because the headphones are
    /// drawn to fit that one.
    var hasHeadphones = false

    func book(for activity: Activity) -> FlipBook {
        let book = plainBook(for: activity)
        guard hasHeadphones, case .sticker = book.still else { return book }
        return FlipBook(pages: [], still: book.still, onlyPage: book.still)
    }

    private func plainBook(for activity: Activity) -> FlipBook {
        switch activity {
        case .studying, .inClass, .working, .meeting, .packing:
            // All of these borrow the study desk until they have their own drawings.
            let picture = "Stickers/studying-0"
            let pages = (0..<StudyDesk.steps).map { Page.stickerAtDesk(picture, step: $0) }
            return FlipBook(pages: pages, times: 1, still: pages[pages.count - 1], onlyPage: pages[pages.count - 1])
        case .resting:
            return book(for: .rest, endingOn: 8)
        case .walking:
            // Stand-in until there is walking art.
            return book(for: .didIt, endingOn: 0)
        case .hangingOut, .stretching:
            return book(for: .didIt, endingOn: 0)
        case .scrolling:
            return book(for: .funny, endingOn: 0)
        case .eating, .drinking:
            // Stand-in until there is eating art.
            return book(for: .treat, endingOn: 0)
        case .breathing:
            // Stand-in: one calm picture with her eyes closed.
            let calm = Page.sticker(Mood.rest.picture(6))
            return FlipBook(pages: [], still: calm, onlyPage: calm)
        }
    }

    func book(for mood: Mood) -> FlipBook {
        book(for: mood, endingOn: Mood.frameCount - 1)
    }

    func book(for moment: Moment) -> FlipBook {
        let atRest = book(for: Activity.hangingOut)
        // The headphones only fit the picture she rests on.
        guard !hasHeadphones else { return atRest }
        let mood: Mood = switch moment {
        case .selfie: .bigOne
        case .music: .moment
        case .pouting: .avoidedIt
        case .posing: .treat
        case .bubblegum: .funny
        case .daydreaming: .rest
        }
        var book = book(for: mood)
        book.still = atRest.still
        return book
    }

    private func book(for mood: Mood, endingOn last: Int) -> FlipBook {
        FlipBook(
            pages: (0..<Mood.frameCount).map { .sticker(mood.picture($0)) },
            still: .sticker(mood.picture(last)),
            onlyPage: .sticker(mood.picture(mood.bestFrame))
        )
    }
}

struct AvatarCharacter: TinyCharacter {
    let look: AvatarLook
    var drink = Drink.coffee

    func book(for activity: Activity) -> FlipBook {
        guard activity != .studying, activity != .inClass else {
            let pages = (0..<StudyDesk.steps).map { Page.avatarAtDesk(look, step: $0) }
            return FlipBook(pages: pages, times: 1, still: pages[pages.count - 1], onlyPage: pages[pages.count - 1])
        }
        // An avatar moves by itself, so there are no pages to turn.
        let page = Page.avatar(look, pose(for: activity))
        return FlipBook(pages: [], still: page, onlyPage: page)
    }

    func book(for mood: Mood) -> FlipBook {
        // The mood moves by itself. The pages only keep it on screen until its end.
        let page = Page.avatar(look, .mood(mood))
        return FlipBook(pages: Array(repeating: page, count: 30), times: 1, still: page, onlyPage: page)
    }

    func book(for moment: Moment) -> FlipBook {
        let page = Page.avatar(look, .moment(moment))
        return FlipBook(pages: [], still: page, onlyPage: page)
    }

    private func pose(for activity: Activity) -> AvatarPose {
        switch activity {
        case .resting: .sleeping
        case .eating: .eating
        case .walking: .walking
        case .working, .meeting: .working
        case .packing: .packing
        case .breathing: .calm
        case .drinking: .drinking(drink)
        case .stretching: .stretching
        case .scrolling: .scrolling
        case .hangingOut, .studying, .inClass: .hanging
        }
    }
}

/// Her, as chosen in the app. The avatar is the one made on the iPhone.
func chosenCharacter(usesStickers: Bool, hasHeadphones: Bool = false) -> any TinyCharacter {
    usesStickers ? StickerCharacter(hasHeadphones: hasHeadphones) : AvatarCharacter(look: .load(from: ActivityStore.shared) ?? .female, drink: MyDay.load().drink)
}
