# Tiny Us: the plan

## Where we are (26 December 2026)
**Done and on GitHub:** stage 1 (she lives on the watch and the watch face), stage 2 (calm), stage 3 (study timer) and stage 4 (sleep: a dark screen that keeps a thought until morning).

**Still to try on the real watch:** a full 15 minute study session with the app closed, speaking a thought, a thought coming back in the morning, and the back arrow on the sleep screen.

**Remember:** with the free Apple account the app stops opening after 7 days, until it is installed again.

**Next:** stage 5, make your own avatar.

## The idea
Raise your wrist and see a tiny person: you, or your partner. They are doing what that person is really doing: studying, walking, resting. Lower your wrist and it is gone.

## How it should feel
- Subtle. A one second glance, not something to watch.
- Kind. Friend first, and a funny strict mom only when needed. Never teasing when someone is sad or anxious.
- Private. You only share what you choose.

## The bubble look
Each person lives in their own soft round bubble. A poke makes it wobble. Hiding shows the owner a cloudy bubble; everyone else just sees a neutral pose. A friend group is "your bubble". Keep it soft and still, not glossy.

## On the watch
| Where | What shows |
|---|---|
| Watch face | A small still picture of the character in their current pose. No animation |
| Tap it | The app opens. The character plays the animation once or twice, then rests |
| Wrist down | Animation stops. On an always-on screen, hide the character and any status |

Watch face widgets show still pictures and have a daily refresh budget. Apple says a widget people look at often typically gets about 40 to 70 refreshes a day. So update on real changes only, and never promise "live".

## Stage 1: she lives on my watch
No accounts, no internet, no AI.
- Character on screen with all 8 moods
- Pick an activity: studying, walking, resting, eating, working, breathing
- The character takes that pose, and the watch face widget shows it
- Animation stops when the wrist goes down
- The app and the widget share her activity through an App Group. Checked on the real watch with a free Apple account: the widget could read what the app wrote

Done when: it runs in the watch simulator and on Akanksha's watch, and the widget changes when she picks an activity.

## Stage 2: calm
Three helpers, built one at a time. Tap "breathe", then pick one from big buttons.
1. Box breathing: in 4, hold 4, out 4, hold 4, for 1, 3 or 5 minutes in whole rounds
   - A soft line runs around the screen edge: up on breathe in, across on hold, down on breathe out, back on hold
   - She grows and settles with the breath, eyes closed
   - A wrist tap at each change, softer for holds, so nobody has to look
   - "Dizzy? Stop and breathe normally." No heart rate numbers, scores or streaks
   - Arm down: Apple's mindfulness session keeps it going, and only a dim line shows
2. A long, slow breath out: in 4, out 8, no holds. The line goes up on breathe in and takes the long way round on breathe out
3. 5-4-3-2-1: things you can see, touch, hear, smell and taste. One line per screen, tap when ready, no timer. It waits if the wrist goes down for up to 3 minutes

Done when: you can follow it with your eyes closed.

## Stage 3: study timer
- She quietly studies with you at her desk, with very little on screen
- Pick a length, as in the prototype: 15, 25 or 50 minutes
- No points and no streaks. Stopping early is fine
- The app only remembers when the session ends, so you can leave it. App closed at the end: one silent notification. App open: she taps instead
- That notification counts toward the 10 a day (`mostPerDay` in `NoticeBudget`, once 3). When they are used up, the timer still works, without the tap

Done when: you can start it, forget about it, and get one soft tap at the end.

## Stage 4: sleep
- A very dark screen
- Save a late-night thought quickly, so it is there in the morning
- Thoughts stay private to you: on this watch only, never on the watch face or in a notification
- A thought comes back when the app is opened after 5 in the morning, at least 3 hours later. "Got it" deletes it

Done when: you can save a thought in the dark without waking up properly.

## Stage 5: make your own avatar
- Built on the iPhone, shown on the watch. The drawings are in prototype/avatar.js, and prototype/avatar-parts.html shows them all. They replace the flat ones in prototype/avatar-maker.html
- Steps: 1 style test (done), 2 all the parts (done), 3 on the watch: 3a she moves on the watch (done), 3b she does what you do (done, below), 3c the watch face (done), 3d the 8 moods (done), 4 the maker on the iPhone
- She does what you do:
  - You choose only two things, because you do them together: turn the crown one step up for studying (the timer), one step down for breathe. The middle is her own day, where the rest happens by itself. Keep it this simple
  - By the clock: sleeping, a morning drink for an hour after getting up, lunch for half an hour, working in work hours. The "sleep" button is there from an hour before bedtime until you get up
  - By the watch's motion sensor: walking when you walk, stretching when you get up after about an hour of sitting. This can be a few minutes late
  - Scrolling when Instagram or YouTube is open. The iPhone's Shortcuts app tells TinyUs, because a free account can't use Screen Time. She never counts it and never tells you to stop
  - Who wins, from first to last: scrolling, what you picked with the crown (for an hour), moving, the clock. After scrolling she goes back to what you picked, for what is left of its hour. Turning the crown while she scrolls also wins, because it is newer
  - If "Stop Scrolling" never arrives, scrolling ends by itself after 30 minutes
  - Headphones are something she wears on top of any activity: the Shortcuts actions Headphones On and Headphones Off. Resting with headphones, she nods gently. On stickers she stays on one picture, and the tapped moods have no headphones
  - The watch face follows the day too, with a plan of a few pictures for the next hours: the clock, what you picked, scrolling and headphones, and a new little moment every 20 minutes. The iPhone wakes the watch up to 50 times a day for this. It can be late. Walking and stretching only show in the open app
  - When she is hanging out, she does a random little thing each time you look, and changes every few seconds: selfie, music, pouting, posing, bubblegum, daydreaming. Stickers play one of the moods instead
  - Shortcuts and the watch face work on the real iPhone and watch (26 December 2026, Akanksha: "it works great"). In the last measured test the news took under half a second. Once, when the iPhone did not count TinyUs as being on the watch face, "stop" took 22 seconds
  - Everyone sets their own day next to their avatar, in "My day": bedtime, getting up, lunch, work days and hours, coffee, chai or tea
  - Order: the poses on the Mac (done), then on the watch (done, movement still to be tried on a real walk), then scrolling with the iPhone app (done), then the watch face (done)
  - Until the maker is on the iPhone, everyone has the same day: bed at 11 pm, up at 7, work Monday to Friday from 9 to 5, lunch at 1, coffee
- Style: as close to Akanksha's stickers as we can get. Big shiny eyes, soft shading, flowing hair with strands, warm dark lines. The prototype's flat look is too plain
- Touch and hold her on the watch to switch between stickers and avatar
- Avatars move: they blink, breathe and sway a little, and their hair follows. Calm, never bouncy
- Works like Snapchat's avatars: female or male comes first and changes the face, the body and which parts are offered. Facial hair and the turban are for male, the headscarf, long lashes, lip colours and hoops are for female
- Choices, in tabs: Face (skin, eye colour, eyebrows, lashes, lips, facial hair), Hair (style, colour), Extras (headwear, glasses, earrings), Clothes (style, colour)
- Everyone can use this, Akanksha too. She can switch between her stickers and an avatar at any time
- Saved as a small set of choices, so sending it to a partner or friend is tiny and quick
- Every activity must work for every avatar: draw activities once as poses and props, then put the avatar into them
- Adding a new hairstyle or outfit should mean adding one drawing, not changing other code

Done when: two very different avatars both look right hanging out, studying, resting and breathing, at full size and as a small watch face picture.

## Stage 6: couples
- Two people pair with a one-time code. Each uses their own avatar from stage 5. Each watch shows the OTHER person
- You choose your own activity on your watch. Your partner sees your character doing it
- The watch may suggest ("Looks like you're walking. Show that?") but never shares without a tap
- A status fades to a neutral pose after 2 hours, so nobody looks stuck
- "Poke": one tap on the wrist. Limit 3 a day each

- "In sync": when both people pick the same activity, their bubbles float together and join. Shown quietly in the app, no notification

Privacy rules, not optional:
- Never share location, heart rate, chats, worries, notes or logs
- Hide button: shows a neutral pose. The partner is not told
- Either person can unpair at once. Their character disappears from the other watch
- No history of past activities, and no "last seen" time

Decide together before building: CloudKit or a small server. Compare cost, work, and whether both people need Apple devices. Check what needs the paid Apple Developer Program.

Done when: two watches (or two simulators) show each other's activity.

## Parked: friends
Not now. Kept here so the idea isn't lost.
- A small private group, up to 6. Everyone's character together in one little scene
- Updates now and then, not live
- Each person picks who sees them. Same privacy rules as stage 6
- More activities and outfits, added as data files, not new code

## Later, maybe
Low battery nudges, leave-now reminders, holiday looks, weekly recap.

## Not doing
Talk to her: dropped on 26 December 2026. It needs a paid AI service and a server.

Bedtime stories: tried on 26 December 2026. The watch's own voices sound too robotic, and it is not what the app needs now.

Ads, payments, streaks, public profiles, location sharing.

## New art needed
Same style, transparent background, 9 frames: walking (with legs), eating, working on a laptop, breathing with eyes closed, neutral.
