# Ghumanz Workout

A family workout app that runs entirely in the browser. No accounts, no database, no server storing your data. Everything personal stays on the phone it was earned on.

**Live site:** https://harryghumanz.github.io/Workout/

## What it is

- Two plans behind one switch: **Male** (brass gold) and **Female** (soft pink). Each phone remembers its choice and opens on the same plan next time.
- First open asks for a **nickname** once. Every tick and every log on that phone is kept under that name, so each family member's record stays separate.
- A **Goal** question is asked once per person and remembered on that phone: Lean, Build Muscle, Shred, or Stay Fit. Sets and reps for every exercise come from the goal, using schemes built from recent exercise-science research (3 sets standard, big lifts capped at 4, no 5-set exercises; Shred keeps the same weights and reps as Build Muscle). The Now card shows sets and reps once, in the summary line at the top, plus plain-text effort and rest hints (no timers).
- Answered setup questions (plan, goal, nickname, and on the Female side Gym/Home, treadmill, and level) live in **Settings**, behind the gear button. **View Logs** stays outside Settings, one tap away.
- In Train mode each exercise slot offers 4 to 6 exercises for that muscle to pick from, so a busy gym never blocks the session; a session holds at most 4 exercises per muscle, with the forearm extras riding along on arm days. One optional superset finisher (an opposite-muscle pair) is offered at the end of every session; it is not part of the plan, starts only when tapped, and counts in Logs only if done.

## Male plan

- 4 days: Monday Chest & Triceps, Wednesday Back & Biceps, Friday Shoulders & Abs, Saturday Legs.
- Two week plans that alternate: Weeks 1 & 3 run the Main plan, Weeks 2 & 4 run the Alternative plan.
- Every exercise carries a photo, the main muscle it works (and what assists), and a set-by-set Completed tick.

## Female plan

- 4 days built for working women, on the same days as the male plan: Monday Upper Body, Wednesday Lower Body & Glutes, Friday Full Body, Saturday Glutes, Core & Cardio.
- **Gym or Home:** pick where you train and the exercises follow that choice.
- **Intensity ladder, on demand:** Level 1 Foundation, Level 2 Building, Level 3 Progressing, Level 4 Confident. Each level swaps in the next-step version of the exercises. Nothing advances on its own; step up when you are ready, roughly a level every week or two.
- Her own exercise photos (a woman performing each exercise), and a treadmill finisher closing every day.

## Logs

- There is **no reset button**. At midnight the finished day banks itself into Logs, dated to the day you did it, and the ticks clear for a fresh start.
- A completion chart, the full session history, and a five-stage **Fitness Journey** (Started Strong through Living Strong) with honest totals: workouts, sets completed, day streak, stages reached.
- **Progress Photos:** a dated photo timeline, stored only on your phone.

## Backup and restore

- **Back up my logs** saves one small file. Keep it anywhere: Files, OneDrive, or email it to yourself.
- On a new phone, open the app, choose **Restore from backup**, pick that file, and your whole history is back.

## Privacy by design

- No database, no account, nothing to sign up for. The published page contains no personal data at all.
- Ticks, logs and progress photos live only in the phone's own storage, under your nickname.
- A normal phone-to-phone transfer carries your data to the new phone. A fresh setup without restoring wipes it, which is exactly what the backup file is for.

## Files in this repo

- `index.html` — the whole app in one file, photos embedded, served by GitHub Pages.
- `app-icon-180.png`, `app-icon-167.png`, `app-icon-152.png` — the gold G home-screen icons.

## Updating the app

Replace `index.html` with a new build and commit. GitHub Pages republishes within a minute or two. The icons only change if the icon files themselves are replaced.
