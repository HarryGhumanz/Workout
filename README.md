# Workout

The Ghumanz family workout app (it installs under the name "Workout"). It runs entirely in the browser. No accounts, no database, no server storing your data. Everything personal stays on the phone it was earned on. The app does the work; the person trains.

**Live site:** https://harryghumanz.github.io/Workout/

**Icons:** every icon link (icon, shortcut icon, apple-touch-icon) points at the app-icon-152/167/180.png files with a ?v=3 tag; no icon is embedded in the page. An embedded apple-touch-icon-precomposed link carrying the old small G survived earlier exports and iOS kept preferring it on Add to Home Screen, so it was removed for good.

## What it is

- Two plans: **Male** (brass gold) and **Female** (soft pink). Wording is consistent everywhere: Male and Female, his with Male, her with Female. Each phone remembers its plan and opens on it next time.
- First open asks for a **nickname** once. Every log on that phone is kept under that name, so each family member's record stays separate.
- A **Goal** question is asked once per person and remembered: Lean, Build Muscle, Shred, Lose Weight, or Stay Fit. Sets and reps for every exercise come from the goal, using schemes built from recent exercise-science research (3 sets standard, big lifts capped at 4, no 5-set exercises; Shred keeps the same weights and reps as Build Muscle; Lose Weight keeps loads up at 2-3 sets, compounds 8-10 reps and isolation 10-12 reps, paced to keep moving). The Now card shows sets and reps once, in the summary line at the top, plus short effort and rest hints in words (no timers).

## How a session runs

- **Guided steps, one screen at a time.** Each question and each exercise is its own full screen; the step layer covers the whole screen and the page behind it is locked, so nothing peeks or scrolls through. Every step fills the full height of the phone screen the same way; on question screens the choices sit directly under the question, and on training steps the main action rests at the bottom. A segmented progress bar (tall, solid blocks) sits fixed at the top and fills block by block as the session advances. Back and End session sit together as a pair at the bottom of every training step, below the main action. Every exercise photo is a WebP file in `assets/exercises/`; a photo that cannot load is hidden, never a placeholder box.
- **Every exercise shows its photo.** Picker cards and the Now card alike carry the exercise's photo, warm-ups included; no exercise is ever presented as text only. The Session Complete screen lists what was just done (one compact row per exercise with its sets) and offers Review & Finish, the optional finisher, or a plain Done straight Home, since everything is already in Logs.
- **Equipment is asked once, on both plans.** Before the first session the app asks where you train: a gym with proper equipment, or no equipment at home. No equipment means bodyweight work only, on every path (scheduled days, recommendations, custom sessions, and the picker, which hard-filters equipment exercises out): her home library is all floor and bodyweight movements, and his is a full bodyweight plan (push-ups, chair dips, bodyweight squats and lunges, floor core work), each exercise with a photo showing the equipment-free version. The answer is saved per person and afterwards changes only in Settings. Choosing Gym also asks Machines only, A mix or Free weights only; that sets the exercise picker's All / Machines / Free weights filter, which can be changed on any day. Sessions with two or more muscles show a Train now switch to jump between muscles in any order.
- **Her sessions are capped by level:** 4 main exercises at Level 1, 5 at Levels 2 and 3, 6 at Level 4 (warm-up and treadmill finisher not counted), so a beginner's day stays short. A finished session closes itself: it can never reappear as "in progress".
- **A dedicated Home page is the app's base:** the app opens on it, the Home button lands on it, and finishing a session returns to it after the congratulations. Home fills the full screen height like the step screens. It shows the person's name and plan, today's recommendation as one big action (Start, Resume, or Done), a short today status line, and one full-width entry to Last session (a compact summary of the most recent session in the Logs: its name, Completed or Ended early, total sets, tier/level, Gym or No equipment, the date and the muscle areas covered, never the exact exercise list; the completion card appears only at the moment a session finishes and never returns through navigation). Workout, Logs and Settings are three tabs in a floating pill tab bar at the bottom (in thumb reach), shown on Home, Logs and Settings only; workout and setup screens cover it. Settings opens as a full-width page of its own, and leaving it is a tap on another tab. On the recommendation step, the single alternative is "Something different", which opens one choice screen listing the plan's other sessions plus a "Build my own" entry into the custom builder. Sessions are never tied to weekdays anywhere they are offered as a choice: the picker asks "Which combination?" and its cards carry the combination name with exercise and set counts only, and the plan-view session cards likewise show just the combination name and set count. The whole app holds to a centered portrait-width column (max 430px) at any screen width, so landscape phones and wide screens show the same single column with no sideways scrolling or sliding; the setup and training step layers themselves span the full viewport with the card held to that column inside, so no underlying page can peek in at the sides. The Workout and Logs tabs are pure view tabs: tapping Workout shows the Workout page (Home) and never starts a session; sessions begin only from the Start, Resume and Train another session buttons inside the page. Combination cards lead with a photo from that combination's own exercises (her photos on her plan, his on his) on every picker: Which combination?, Something different, and the recommended session card. The Home card opens with a greeting row (initial avatar, time-of-day hello, name and a Lvl badge), then a This week bar toward the four-sessions-a-week goal, then a compact stats strip of three real Logs figures: total sessions, total sets and day streak (the streak counts training days only: the number of distinct days with a banked session, so rest days and gaps never break it). The header banner is orientation-specific: banner-portrait.webp (1122 x 1402) in portrait and banner-landscape.webp (2170 x 725) in landscape; both load from `assets/` (larger originals also sit in the repo root), and a small embedded banner remains as a fallback if a file is missing. Every full-screen page sizes itself to the screen's measured height (a --app-h value kept current on resize and rotation), not just 100dvh, so pages fill the phone screen edge to edge with no dead band at the bottom. The portrait header is shortened (1122 x 252 box, crop band on the most recognisable slice of the photo; landscape keeps its exact 3:1), the Ghumanz script sits small and blended (warm champagne at reduced opacity) in the image's lower-left corner, and the orientation swap re-checks on rotation, resize and pageshow. Every page is designed to fit a single phone screen with no scrolling, and the app is portrait-only in behaviour: a phone held sideways gets a full-screen rotate-back prompt (iOS gives web apps no true orientation lock). The Home plan line shows the current level with its Settings name (Foundation, Building, Progressing, Confident). A "This week" block under the stats strip shows concentric rings in the Session Complete congratulations palette (gold, pink, white), one per muscle group, filling with this week's logged sets for that muscle from ANY session (each Logs record banks a per-muscle breakdown), the target being the most sets that muscle gets in any single session of the plan. Whole Body is not a group of its own: whole-body exercises count toward the specific muscles in their "Also" list. On the Female plan, two on-demand extra sessions have their own guided exercises: Yoga (six poses with hold counts) and Cardio (six time/effort blocks); the rotation recommendation still turns on her four main combinations only, and her "Which combination?" question presents all six sessions as circular photo chips. The last-session question (both plans) shows every muscle as a round photo tile; any mix can be ticked, and the suggestion then picks the next session that avoids those muscles, or builds one from the untrained muscles when no plan day is fully fresh. On load or refresh, a phone with its nickname set always opens on Home; a missing goal never forces the setup flow at boot (sessions run on Stay Fit until a goal is picked, and the flow asks for it when a session starts). The header carries no calendar copy and no days-per-week tagline: no "today is X day" line and no weekday chip, since the app follows the rotation, not the calendar. The exercise library carries no duplicates: the same movement never appears under two names, and a session can never contain a movement twice.
- **The app recommends from your history.** Starting a session never leads with the calendar. If Logs hold past sessions, the app detects the last session and recommends the next one in the plan's rotation. With no logs yet, it asks once what you trained last time, and the options are the plan's own session names (Male: Chest & Triceps, Back & Biceps, Shoulders & Abs, Legs. Female: Upper Body, Lower Body & Glutes, Full Body, Glutes, Core & Cardio), plus "I haven't trained yet" and "Something else / I don't remember", which start at the first session. The scheduled day is only the fresh-start fallback. Recommendations name the session only, never a weekday: the rotation decides what is next, and it can be trained any day.
- **Warm-up first:** a 5 to 10 minute treadmill walk opens every session. On the Female side she chooses treadmill first or stretching first with the treadmill to finish.
- **Exercise picker:** each slot offers 4 to 6 exercises for that muscle from the library, so a busy gym never blocks the session. A session holds at most 4 exercises per muscle; the forearm extras ride along automatically on arm days (overhand grip with Triceps, underhand barbell with Biceps).
- **No ticking, no Save button.** One tap moves to the next exercise. Every finished exercise writes into that day's log immediately, so a crash or a closed app loses nothing. An **End session** button ends early at any point and keeps the partial progress.
- **One optional finisher** is offered at the end of every session, headed "Still have energy?": up to four individual exercises drawn from the session just trained (matching the gym/no-equipment choice, none already done) on the review sheet and the Session Complete screen. The person picks ONE and does that single exercise to failure on its own Now card. It starts only when tapped and counts in Logs only if done. The review sheet scrolls as one region (list and finisher offer together) with Done and Keep training pinned at the bottom.
- Finishing the whole workout ends on a graffiti-style congratulations screen. Ending early closes on a calm, encouraging screen instead ("Every set counts."), with the honest partial count; the session is named as ended early, never as done. Both closing screens exit through a Home button (to the Home page) and View Logs. On the review sheet, Keep training shows only while something is still unticked; once everything is done it is replaced by View Logs and Go Home, and Done always closes the sheet. Restoring a backup lands on Home with the restored profile and Logs in place, never on a blank step.
- In-app wording is kept to a few selected motivational words at a time, set large. Nobody reads paragraphs in a gym.

## Settings

- Answered questions are never asked again. Standing choices live in **Settings** as a lean list of rows showing the current value (Plan, Name, Goal, Training at, and per side Level and Week, or Treadmill and Level). Tapping a row opens only that one choice to change it. **View Logs** stays outside Settings, one tap away.
- **Levelling up is automatic, with one-tap Undo:** after about two weeks of consistent logged training, the next session simply starts one level up, and its first card says so with an Undo. Undo restores the old level; either way it is not raised again for at least two weeks.

## Male plan

- 4 days: Monday Chest & Triceps, Wednesday Back & Biceps, Friday Shoulders & Abs, Saturday Legs.
- Two week plans that alternate: Weeks 1 & 3 run the Main plan, Weeks 2 & 4 run the Alternative plan.
- Every exercise carries a photo, the main muscle it works, and what assists.

## Female plan

- 4 days, on the same days as the Male plan: Monday Upper Body, Wednesday Lower Body & Glutes, Friday Full Body, Saturday Glutes, Core & Cardio.
- **Gym or Home:** pick where she trains and the exercises follow that choice.
- **Intensity ladder:** Level 1 Foundation, Level 2 Building, Level 3 Progressing, Level 4 Confident. Each level swaps in the next-step version of the exercises.
- Her own exercise photos (a woman performing each exercise), and a treadmill finisher closing every day unless treadmill is set to No in Settings.

## Logs

- Sessions appear in Logs as they happen; there is no save step. At midnight the finished day banks itself, dated to the day it was done, and the next day starts fresh.
- A completion chart, the full session history, and a five-stage **Fitness Journey** (Started Strong through Living Strong) with honest totals: workouts, sets completed, day streak, stages reached.

## Backup and restore

- Both buttons are in **Settings**, under Keep a copy. **Back up my logs** saves one small file. Keep it anywhere: Files, OneDrive, or email it to yourself.
- On a new phone, open the app, choose **Restore from backup**, pick that file, and your whole history is back.
- Banking never duplicates a session: if a day is banked again (the morning-after rollover, or the reload right after a restore), a record for that date, plan and day already in Logs stays the one copy, whatever its set counts say. A restored backup shows exactly the sessions in the file, no more.

## Privacy by design

- No database, no account, nothing to sign up for. The published page contains no personal data at all.
- Logs live only in the phone's own storage, under your nickname.
- A normal phone-to-phone transfer carries your data to the new phone. A fresh setup without restoring wipes it, which is exactly what the backup file is for.

## Less work during a session

- **Usual picks fill themselves in.** Each exercise slot remembers what was picked there. Pick the same exercise twice in a row and from then on that slot skips the picker and starts on it; a "Swap exercise" link on its card (shown until the first set) brings the picker back.
- **Easing back in.** If the last session was more than a week ago, every exercise with 3+ sets drops one set for that day, with a short "Easing back in" note. Nothing to set.
- **Backup when it matters.** Every 10 sessions since the last backup, the closing screen's View Logs button becomes Save backup.
- **Big Done, small exits.** Done is the one large button on a training card; Back and End session sit small at the far edges so they are hard to hit by accident.
- **Works offline.** `sw.js` caches the page and every photo after the first visit, so the app opens and shows photos with no signal.

## Files in this repo

- `index.html` — the whole app (markup, styles and code) in one file, served by GitHub Pages.
- `assets/exercises/*.webp` — every exercise photo, loaded only when shown and cached by the phone. The page needs this folder beside it: a copy of `index.html` opened on its own shows no photos.
- `assets/banner-portrait.webp`, `assets/banner-landscape.webp` — the header banners.
- `sw.js` — offline support. Its file list matches `assets/`; when photos are added or changed, update the list and bump `VERSION` so phones fetch the new set.
- `app-icon-180.png`, `app-icon-167.png`, `app-icon-152.png` — the gold G home-screen icons.

## Updating the app

Replace `index.html` (and any changed files under `assets/`) with a new build and commit, and update this README in the same commit so it always describes the current app. GitHub Pages republishes within a minute or two. The icons only change if the icon files themselves are replaced.

## Update 2026-12-03 (voice review batch)

- Effort cue on the training Now card for every step, driven by goal and level (Build Muscle: "Hard sets · near failure"; Stay Fit: "Steady effort · good form"; beginners one notch softer), large and bold, 3-4 words.
- Backup files are named <Nickname>_workout_backup_<date>.json.
- Yoga rebuilt as genuine yoga with its own in-program goal: Flexibility (8 poses, longer holds) or Overall health (balanced 8 poses); breath-linked, closes with 3-minute Savasana, beginner-safe.
- Cardio rebuilt around heart-rate effort with its own in-program goal: Endurance 40 min steady, Fat loss 37 min intervals (6x 1 min hard / 2 min easy), Heart health 30 min moderate; warm-up and cool-down in every variant, RPE/talk-test cues.
- Strength, Yoga and Cardio are structurally distinct programs; goals shape each program from inside it.
- Home rings: exactly six (Chest, Back, Arms, Shoulders, Legs, Core); Arms combines biceps, triceps and forearms; glutes and hip flexors count to Legs; honest counts past target, and a ring over target changes colour to signal overtraining; rounded dot cap at each arc's leading end.
- "Train another session" is now a filled pill button in the Start style and plan colour.
- Logs rebuilt: one-screen non-scrolling landing telling the overall story (progress sparkline, totals pills, Fitness Journey door with stage dots, four compact recent sessions); no repeat of Home's rings or stats; All sessions, the full Journey and per-session summaries one tap deeper.

## Photo credits

From Wikimedia Commons, resized and converted to WebP:

- `assets/exercises/photo-chest-press-machine.webp`: "Girl doing chest press machine exercise", CC BY 2.0. https://commons.wikimedia.org/wiki/File:Girl_doing_chest_press_machine_exercise.jpg
- `assets/exercises/photo-smith-machine.webp`: "Bench press Machine", CC BY-SA 4.0. https://commons.wikimedia.org/wiki/File:Bench_press_Machine.jpg

## Yoga photo credits

Yoga pose photos (`assets/exercises/her-yoga-*.webp`) are from Wikimedia Commons, resized:
Yoga at Your Park – Bitilasana (public domain); Uttanasana finita (CC BY-SA 4.0); Āñjaneyāsana, Julija Zora Mazover (CC BY-SA 4.0);
Paschimotanasana, Bhujangasana, Tadasana and Vriksasana Yoga-Asana Nina-Mel (CC BY 3.0); Kapotasana – Pigeon pose (CC BY 2.0);
Shavasana (CC BY-SA 3.0); Rocket-yoga-02 (CC BY 4.0);
Virabhadrasana II – Warrior II Pose; Balasana zamkovoi. See each file's Commons page for author and licence.

Most yoga pose photos (`her-yoga-*.webp`: mountain, tree, warrior-2, triangle, forward-fold, half-fold, low-lunge, down-dog, puppy, plank, cobra, childs-pose, bridge, seated-fold, head-to-knee, seated-twist, boat, easy-seat, savasana) are by Margaret Young (@wildsoulmagsyogi) on Unsplash, used under the Unsplash License, cut out and placed on a dark backdrop. Cat-Cow and Pigeon remain from Wikimedia Commons as credited above.
