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

## The watch face shows a blank circle instead of her

The watch refuses a widget if any one picture in it is too big: about 112 pixels a side on a 42mm watch, and less on smaller ones. The log says `imageTooLarge`. The limit is per picture, so `TiledPicture` in `TinyUs/Shared/FaceView.swift` cuts her into small tiles. Keep every tile at 90 pixels or less.

## She is grey on the watch face

X-Large turns widgets grey for every colour except one. Edit the face, go to Color, and choose **Multicolor**.

## TinyUs disappears from the watch by itself

It happened on 25 December 2026, about 5 minutes after an install. The likely cause: the watch app was set up to depend on the iPhone app, and the iPhone app was not on the phone. We didn't catch the watch in the act, so this is not proven.

The fix we made: `WKRunsIndependentlyOfCompanionApp` is now YES (in Xcode: the watch target > General > Deployment Info > Supports Running Without iOS App Installation).

When the app is removed, everything it saved on the watch goes too, including night thoughts. A normal update keeps them.

## The avatar moves slowly, or Xcode's previews don't work

The avatar is drawn in code, 10 pictures a second. Without optimisation the watch is too slow for that, so the project uses `-O` for Debug too (Build Settings > Swift Compiler - Code Generation > Optimization Level). Xcode's previews may need `-Onone`. Change it for a moment if you want a preview, then change it back.

## The iPhone says TinyUs can't be opened, or "Untrusted Developer"

With a free Apple account, you have to say once that you trust the app. On the iPhone: Settings > General > VPN & Device Management > your Apple Account under Developer App > Trust.

## The iPhone simulator never talks to the watch simulator

In the 27.3 simulators the link between iPhone and watch (WatchConnectivity) never starts. The log shows "failed lookup: com.apple.appconduitd.device-connection". It is not our code. Test this part on a real iPhone and watch.

## An empty bubble on the watch face, with only the word

The watch face has its own small set of pictures in `TinyUs Widget/Assets.xcassets`. If a sticker is missing there, the bubble is empty, even though the app looks fine. The test `theWatchFaceHasEveryStickerItNeeds` now catches this. Avatars are drawn in code, so they need no pictures.
