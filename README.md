# Tiny Us

A tiny version of you, or of your partner, living in an Apple Watch. Raise your wrist and see a small character doing what that person is really doing: studying, walking, resting. Lower your wrist and it is gone.

It is meant to be calm and kind: no sound by default, no streaks, no points, no ads.

## Work in progress

I'm building this one small step at a time, and learning Swift along the way.

- **Now:** a blank watch app with a linked iPhone app
- **Next:** the character on the watch, with moods, activities and a watch face widget
- **Later:** guided breathing, an avatar maker, and sharing with a partner or friends

The full plan is in [docs/PLAN.md](docs/PLAN.md).

## Run it

You need a Mac with Xcode (built with Xcode 27.3) and its watchOS simulator.

1. Clone this repo and open `TinyUs/TinyUs.xcodeproj`.
2. At the top of the window, pick the **TinyUs Watch App** scheme and an Apple Watch simulator.
3. Press **Cmd + R**.

For the iPhone app, pick the **TinyUs** scheme and an iPhone simulator. Both apps support version 26 and up of watchOS and iOS.

To try the earlier web version, open `prototype/index.html` or `prototype/avatar-maker.html` in a browser.

## What's inside

- `TinyUs/`: the watch and iPhone apps, in SwiftUI
- `prototype/`: the web version that the design comes from
- `assets/stickers/`: the character art
- `docs/PLAN.md`: the idea and the stages
