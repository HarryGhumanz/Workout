# Workout shell (iPhone)

A small native app that opens the live Workout site full screen and
passes it your Apple Health data: Watch workouts, live heart rate,
today's steps / move / exercise, resting heart rate and weight.

**Privacy:** Health data goes from HealthKit straight into the page's
memory on the phone. It is never uploaded, never stored in the page's
saved data and never included in backups. Only this code is on GitHub.

The web app itself still loads from GitHub Pages, so every push updates
the app with no rebuild. The shell also gives a true portrait lock.

## Install on your iPhone (free Apple ID, no paid account)

1. On the Mac, open `ios/WorkoutShell.xcodeproj` in Xcode.
2. Xcode › Settings › Accounts: add your Apple ID (creates a Personal Team).
3. Select the **WorkoutShell** target › Signing & Capabilities:
   - Team: your Personal Team.
   - If Xcode says the bundle ID is taken, change it (for example
     `com.<yourname>.workoutshell`).
   - Check that **HealthKit** is listed; if not, click + Capability › HealthKit.
4. Plug in the iPhone, choose it as the run destination, press Run (⌘R).
   On the phone, turn on Settings › Privacy & Security › Developer Mode
   if asked, then trust your certificate in Settings › General ›
   VPN & Device Management.
5. Open the app and allow Health access.

Free Apple ID limits: the install expires after **7 days**; just press
Run again from Xcode to renew it (your logs are kept). Apple does not
clearly document HealthKit for free teams; if signing refuses the
HealthKit capability, a paid developer account is needed for that part.

## Testing in the Simulator

Launch with `-seedHealth` (Debug builds only) to add sample workouts,
weight and steps once, plus a fake heart-rate reading every 5 seconds.
Set the environment variable `WORKOUT_URL` to load a local copy of the
site, e.g. `http://localhost:8765/`.
