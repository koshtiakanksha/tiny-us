# Tiny Us

<img src="TinyUs/TinyUs/Assets.xcassets/AppIcon.appiconset/AppIcon.png" width="120" alt="The Tiny Us logo: a smiling cartoon face with long dark hair">

A tiny version of you, or of your partner, living in an Apple Watch. Raise your wrist and see a small character doing what that person is really doing: studying, walking, resting. Lower your wrist and it is gone.

It is meant to be calm and kind: no sound by default, no streaks, no points, no ads.

## Work in progress

I'm building this one small step at a time, and learning Swift along the way.

- **Now:** it runs on a real Apple Watch. The character lives in her bubble. She follows your day by herself. Turn the crown or swipe to study or breathe together, or tap her for one of 8 moods. She hides when the wrist is down. A watch face widget shows what she is doing, and tapping it opens the app. Two ways to breathe, a box breath and a long breath out: she breathes with you while a soft line travels around the screen, with a wrist tap at each change. There is also 5-4-3-2-1, for noticing what is around you. She also studies with you for 15, 25 or 50 minutes, with one quiet tap at the end. At night there is a very dark screen that keeps a thought safe until morning. Some activities use stand-in drawings. On the iPhone you make your avatar and set your day, with your calendar if you like. Titles, places and people never leave the iPhone
- **Next:** walking and stretching on the watch face. The whole plan is in `docs/PLAN.md`

The full plan is in [docs/PLAN.md](docs/PLAN.md).

## Run it

You need a Mac with Xcode (built with Xcode 27.3) and its watchOS simulator.

1. Clone this repo and open `TinyUs/TinyUs.xcodeproj`.
2. At the top of the window, pick the **TinyUs Watch App** scheme and an Apple Watch simulator.
3. Press **Cmd + R** to run, or **Cmd + U** to run the tests.

For the iPhone app, pick the **TinyUs** scheme and an iPhone simulator. Both apps support version 26 and up of watchOS and iOS.

To try the earlier web version, open `prototype/index.html` or `prototype/avatar-maker.html` in a browser.

## What's inside

- `TinyUs/`: the watch and iPhone apps, in SwiftUI
- `prototype/`: the web version that the design comes from
- `assets/stickers/`: the character art
- `tools/prepare-stickers.swift`: copies the art into the app and tidies its edges
- `docs/PLAN.md`: the idea and the stages
