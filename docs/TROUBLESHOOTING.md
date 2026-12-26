# Troubleshooting

## The watch won't pair with the Mac

Seen on 25 December 2026, with Xcode 27.3, an Apple Watch Series 11 on watchOS 27.3.1 and an iPhone 13 on iOS 27.2.1.

**What happened**
- Developer Mode was missing on the watch at first.
- Later, the "Pair with MacBook Pro" button showed up on the watch, but tapping it did nothing and no code appeared. The watch and the Mac were on the same Wi-Fi.
- The Mac's log showed it was listening, but no pairing attempt was arriving.

**What fixed it: turn the iPhone completely off while pairing the watch.**

Our best guess at why: when the iPhone is near, the watch sends its traffic through the phone over Bluetooth, so the tap never reached the Mac.

**Steps**
1. On the iPhone, turn on Developer Mode (Settings > Privacy & Security, at the bottom). Connect it to the Mac by cable once.
2. On the Mac, open Device Hub, click the add button and choose a nearby device. Developer Mode only appears on the watch after pairing has been started.
3. On the watch, turn on Developer Mode (Settings > Privacy & Security, at the bottom).
4. Check that the watch is on the same Wi-Fi as the Mac.
5. Turn the iPhone completely off.
6. On the watch, open the Developer Mode page again, scroll to the bottom and tap "Pair with" your Mac. The button can take a couple of minutes to appear.
7. Check that the codes on the watch and the Mac match, and confirm.
8. Turn the iPhone back on.

## She stays on screen when the wrist goes down

This only happens while the app was started from Xcode. With Xcode attached, the watch never dims the screen or makes the app inactive, so she has no sign that the wrist is down. We saw this in a log from the real watch on 25 December 2026.

**To test it properly:** press Stop in Xcode, then open TinyUs from the watch itself. Lower the wrist and she hides. Raise it and she comes back.
