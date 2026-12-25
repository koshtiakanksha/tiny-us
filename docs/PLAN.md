# Tiny Us: the plan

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

Done when: it runs in the watch simulator and on Akanksha's watch, and the widget changes when she picks an activity.

## Stage 2: make your own avatar
- Built on the iPhone, shown on the watch. Follow prototype/avatar-maker.html
- Choices: skin, hair, hair colour, glasses, beard, clothes, clothes colour. Everyone sees every option, with no male or female split
- Everyone can use this, Akanksha too. She can switch between her stickers and an avatar at any time
- Saved as a small set of choices, so sending it to a partner or friend is tiny and quick
- Every activity must work for every avatar: draw activities once as poses and props, then put the avatar into them
- Adding a new hairstyle or outfit should mean adding one drawing, not changing other code

Done when: two very different avatars both look right hanging out, studying, resting and breathing, at full size and as a small watch face picture.

## Stage 3: breathe with me
- Box breathing. A line runs around the screen edge: up on breathe in, across on hold, down on breathe out, back on hold
- The character breathes along. 2 to 8 seconds a side, holds on or off
- Soft wrist taps, so nobody has to look
- "Dizzy? Stop and breathe normally." No heart rate numbers on screen

Done when: you can follow it with your eyes closed.

## Stage 4: couple mode
- Two people pair with a one-time code. Each uses their own avatar from stage 2. Each watch shows the OTHER person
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

## Stage 5: friends
- A small private group, up to 6. Everyone's character together in one little scene
- Updates now and then, not live
- Each person picks who sees them. Same privacy rules as stage 4
- More activities and outfits, added as data files, not new code

## Stage 6: talk to her
- Speak to the character and she answers. Friend mode and mom mode as in the prototype
- Needs a small server that holds the AI key
- If someone talks about hurting themselves: no jokes, be kind, and point them to someone they trust or local emergency help

## Later, maybe
Sleep stories, study timer, low battery nudges, leave-now reminders, holiday looks, weekly recap.

## Not doing
Ads, payments, streaks, public profiles, location sharing.

## New art needed
Same style, transparent background, 9 frames: walking (with legs), eating, working on a laptop, breathing with eyes closed, neutral.
