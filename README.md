# Football Club 2026 — USB development: Agenting Football

Current Play testing delivery: **0.14.8/code51**, package com.agenticfootball.game, signed AAB in Builds/Android. Approved cinematic original Home is implemented; privacy policy is available offline and online. Existing match systems are preserved. See docs/PLAY-TESTING.md for exact validation, file hash and manual upload instructions, and docs/store/ for listing copy/assets guide. Local Play preset and saved release manifest match the reported Closed Testing release 0.14.8/code51. Play Console was not accessed during repository synchronization.

Last verified phone installation remains **Agenting Football0.14.6/code48** (com.agenticfootball.game.dev); it has not received this new Home artwork. Development progress is retained separately. No new USB install is claimed.

## Gameplay
Blue is your team and Black is the CPU team, each with ten outfield players and one goalkeeper. Control one blue player at a time; the remaining 21 are AI. Three-minute arcade match with separate scores, restart and full-time result. Goals trigger automatic slow-motion replay with skip and a frozen match clock before kickoff. Out-of-bounds now awards last-touch-based corners, goal kicks and throw-ins with arcade restart positioning. Full officiating, fouls, offside and halves remain unimplemented.

On mobile use joystick plus SHOOT (hold for power, release to kick), PASS, SPRINT and SWITCH; without possession, SHOOT/PASS become TACKLE/PRESS. On desktop use arrows, Space, X and Tab. CAMERA toggles close/tactical views. SOUND toggles audio; CREDITS shows third-party attribution.

## New visual and audio direction
The player is an adult anatomical rig with facial geometry, team-kit regions and procedural run/kick motion. The broadcast camera follows play across a105x68 pitch, with penalty-area wing zoom and tactical overview. Teams start in4-3-3. Stadium seating/pitch details and a football material have been added.

English audio reacts to kickoff, passing, shots, keeper clearance, goals, 1/2-minute milestones, the final 30 seconds and full-time results. Goal announcements use a licensed human recording; crowd ambience/cheers are field recordings. Other sentences are synthetic preview narration, not a recorded professional commentator. Captions follow the played line. Audio pauses/resumes with the match and stale commentary is discarded at restart.

This is an improved milestone, not a finished FC Mobile-quality production game. See docs/ART-DIRECTION.md for the remaining art/animation/voice work and docs/THIRD-PARTY-ASSETS.md for licenses.

## Build and test
```powershell
Set-Location D:\football-club-2026
./tools/build-android.ps1
./tools/install-usb.ps1
```
Output: Builds/Android/Agenting-Football-debug.apk, package com.agenticfootball.game.dev, version 0.14.6/code 48, ARMv7+ARM64.

The install script requires one authorized USB phone and preserves data for the development package. This separate package does not import the old installed app's club automatically. The local debug key is reused for upgrades. No keys or generated APKs belong in Git.

Automated tests: tests/gameplay_test.gd and tests/presentation_audio_test.gd cover teams/AI/controls/scoring/lifecycle, adult rig presence, camera readability, valid audio clips, clock triggers, goal priority, mute and commentary reset/resume. Actual phone rendering, skinning, audio latency, AI balance and sustained performance still need USB testing of this revision. See docs/PHONE-TEST.md and docs/BUILD-STATUS.md.

Run ./tools/test-game.ps1 to require explicit pass markers and clean test logs. Use -IncludeSimulation for the longer running-match check.


## Player Lab (free assets study)
PLAYER LAB opens a separate one-player stadium/control scene. HOME returns to the club menu. Current athlete is temporary; CC0 Quaternius lower-body idle/jog/sprint are experimental, with procedural upper body and kicks. See docs/PLAYER-LAB.md. No paid assets were bought.


## 0.9.0 presentation and replay
Broadcast scoreboard separates team names, score and countdown/full time. Goal events record the recent ball/player transforms at 15 Hz in a bounded 66-frame buffer, show a goal card, then play a 0.72-speed elevated goal view. Touch controls and extra menus hide during replay; Skip or automatic completion restores kickoff, collisions and input. Focus loss pauses replay and restart clears it. Recordings are in memory, not video files.

Adult player kits use original jersey patterns, procedural back numbers, skin/hair variation, contrasting shorts, socks and cleats. Match ambient lighting improves visibility. The base model remains the existing free anatomical rig; this is not a new licensed Football League model or commercial-quality animation set.


## 0.9.1 control comfort
Ball diameter is 0.30 m (previously 0.24 m), with matching visual/collision radius and whole-ball goal boundaries. Normal player movement is 4.4 m/s (previously 6.2), sprint 6.4 m/s; AI outfield movement is 4.3 m/s and keeper 4.0 m/s. Shared values apply to Match and Player Lab. Running animation playback and receiver-lead/pursuit estimates follow the lower movement speed. Sprint remains a held-button boost.


## 0.9.2 approved player presentation
Approved group preview applied: player visual scale 1.35 (previously 1.18), ball diameter 0.36 m (previously 0.30 m). Slim black boots use measured foot-bone anchors rather than the old hard-coded lateral offset, with white laces, short dark studs and blue detail. Boot pieces are merged/shared across actors. Running uses relaxed shoulders, bent elbows, arm counter-swing synchronized to authored leg cycles, a small torso lean and bounded foot-height correction. Kick/save poses keep priority. Normal/sprint pace remains 4.4/6.4 m/s. Whole-ball goal checks derive from radius.


## 0.10.0 team shape and movement correction
Replaces recursive opponent-following cover with stable defender/midfielder/forward anchors, ball-side shifts, local marking, separate support lanes and one primary presser with selection hysteresis. Arrival slows near the target and teammate separation extends to 2.5 m. Normal/sprint caps stay 4.4/6.4 m/s; acceleration/braking and actual velocity now drive movement and facing.

Original two-bone leg IK replaces the mismatched generic retargeted running clips in Match and Lab. Foot stance/swing phases scale with actual speed, soles remain level, elbows/arms counter-swing with gait, and a small hip drop preserves contact height. Existing authored_locomotion.gd/CC0 data remain historical study assets, not the active running controller. Reference control/positioning principles and measured limits are documented in docs/GAMEPLAY-REVIEW.md.


## 0.11.0 stadium, entrance and team voice
Original four-sided stadium with tiered stands, stairs, roof/supports, light panels, perimeter boards, tunnel and 3,264 low-poly seated spectators. Crowd bodies/heads are baked into two static vertex-colored meshes to avoid GLES2 instance draw overhead. Match uses the original grass shader. Close camera is nearer; geometry scale remains the approved 1.35.

Fresh matches/restarts start a 13-second skippable team entrance, then two rows of eleven face each other. Clock/ball simulation and touch controls wait until the whistle. Skip/focus pause/restart safely restore formation/collisions and kickoff. Commentary WAVs and captions now say Blue versus Black; legacy internal cue IDs ending _red remain for compatibility. The welcome/whistle is delayed until entrance completion. Crowd/goal recordings stay licensed recordings; other commentary remains synthetic preview speech.

## Movement review 0.11.1
Walking/jogging/sprint cadence accounts for player scale, entrance walks at 1.7 m/s before a broadcast line-up cut, and intro/replay durations follow presentation wall time. The free player mesh now uses 24,657 triangles and stadium architecture batches by material. Eleven checks passed. Installed and launched on Infinix X6817; startup log sampled 25 FPS, not sustained-match certification. See docs/MOTION-VIDEO-REVIEW.md.

## Arm posture 0.11.2
Replaced fixed elbow rotations with an anatomical shoulder/elbow/wrist solution. Idle hands rest beside the body; walking/jogging/sprint use opposing arm swings. See docs/ARM-POSTURE.md for cause, measurements and verification.

Earlier review build: 0.12.0 / code24. See docs/BUILD-STATUS.md for exact validation, restart limitations and the review-only animation candidate.

0.12.1 / code25 integrates the user-approved reference dribble gait: heel recovery, knee drive, chest/pelvis counter-rotation, forward lean and stance grounding. Ball radius is now 0.153 m (15% smaller), shared by rendering and collision in Match and Lab.

## Camera and shot review 0.13.1
Reproduces/fixes stadium roof obstruction at the sideline. Roof architecture uses a camera-excluded layer during gameplay. SHOOT tolerates normal thumb drift, charges in 0.65 seconds and displays power around/above its button. Tap/full base shot speeds are 22/34 m/s in Match and Training. See docs/BUILD-STATUS.md for physical-flight and render checks. Phone acceptance is pending. Google Play tooling is prepared, but final AAB handoff remains deferred by request.

## Smooth pitch 0.13.2
Grass detail now filters with distance, mowing stripes have softer transitions and field paint uses a shared filtered shader. Includes the approved natural corner runs. See docs/PITCH-GRAPHICS.md for measured shimmer comparison and docs/BUILD-STATUS.md for USB build status. Final AAB remains deferred until requested.

Earlier USB review: 0.13.3/code32 raises pitch brightness and ambient fill while retaining smooth grass and natural corners. See docs/BUILD-STATUS.md. No new AAB generated.

## Goalkeeper 0.13.4
Keeper saves now use wrist-aligned two-hand targets, jumping/low/side body motion, timed recovery and hand-height distribution. Six incoming-shot cases and existing affected regressions pass. See docs/KEEPER-HUMAN.md and docs/BUILD-STATUS.md. No AAB generated.


## 0.14.0 red Home, coins and keeper challenges
Approved charcoal/red Home with PLAY MATCH, 0â€“100% actual resource loading, My Squad and a Transfers centre reserved for future player listings. Local economy: one 2M welcome grant, +1M win, -1M loss (floor zero), unchanged on a draw; eligible balances below 2M can request 2M up to three times in a rolling 24 hours. See docs/HOME-ECONOMY.md for persistence and offline limits. Keepers now challenge nearby dribbling attackers and require hand contact for a catch; eight normal/sprint one-on-one scenarios and existing incoming-shot checks pass. No final AAB generated.


## 0.14.1 selected free menu music
Energetic Electro Tune by TinyWorlds (CC0) now plays as a 12-second Home/loading cue, with fades, Sound/Skip, focus pause and automatic stop before gameplay. Transfers/Buy Players explicitly displays Coming Soon and remains disabled for a future update. See assets/audio/music/README.md, docs/THIRD-PARTY-ASSETS.md and docs/BUILD-STATUS.md.


## 0.14.2 player detail and menu refinements
Existing free athlete gains clean short-sleeve kits, font-based numbers, repaired mesh seams, scalp-following hairstyles and a higher-detail face at close camera range. Meshes are shared, and a distance LOD avoids the extra face draw at match distance. Existing movement remains unchanged. EDIT CLUB opens the name editor; first-time users retain the one-time 2M grant. Menu music loops until Play; Transfers/Buy Players remains Coming Soon. See docs/PLAYER-DETAIL.md and docs/BUILD-STATUS.md.


0.14.3 fixes the detailed-face resource exclusion found at the first 0.14.2 phone launch. Both export presets include the original face source, build-android.ps1 validates required APK import/payload entries, and face construction has a safe mobile-mesh fallback. See docs/BUILD-STATUS.md.
