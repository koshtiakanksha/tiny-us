# Tiny Us

A tiny version of you, or of your partner, living in an Apple Watch. For Akanksha and her friends. Not a business.
Read docs/PLAN.md before planning any work. Build one stage at a time and stop at the end of each stage.

## Who you are working with
Akanksha knows Python, web and ML. Swift and Xcode are new to her.
- Use short, simple explanations. Say what to click in Xcode, step by step.
- Explain new Swift ideas in a line or two, so she can talk about the code in interviews.
- After every step, tell her how to see it running.

## Rules
- Subtle always. No sound by default, no streaks, no points, no guilt.
- At most 10 notifications a day in total. Couple updates never send a notification unless someone taps "poke".
- The character is the screen. Avoid menus, lists and settings where possible.
- SwiftUI, watchOS app plus a small iPhone app. No outside packages unless you ask first.
- Never put an API key inside the app.
- Check Apple's current documentation before relying on an API or a limit. Do not guess.
- Build and run in the simulator before saying something works.
- Commit after each working step, with a plain message, then push to GitHub (public repo koshtiakanksha/tiny-us). Check for keys and personal info before each push.
- After each step, tick it off in docs/PLAN.md and move the "Where we are" line. Do it in the same commit.
- Ask before anything that costs money, publishes, or deletes files.

## Look
- Calm and muted. Dark background (#1d191b), soft colours, no bright fills, no white outlines, nothing flashing
- Two kinds of character: Akanksha's own stickers, and avatars built from parts. Every screen must work with both

## Files
- docs/PLAN.md: the idea, the stages and what "done" means
- docs/TROUBLESHOOTING.md: problems we already solved, such as pairing the watch with the Mac
- assets/stickers: 320px PNG frames, 9 per mood, about 120 ms per frame. "studying" has 1 frame
- prototype/avatar-maker.html: the working avatar maker. Its SVG shapes, colours and part names are the source for the watch version. An avatar is saved as a small JSON of choices, never as a picture
- prototype/index.html: the working web version. Use it for behaviour, wording and colours. Do not port it line by line
