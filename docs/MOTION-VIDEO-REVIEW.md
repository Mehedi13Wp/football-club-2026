# Full recording review and movement update — 0.11.1

Reviewed AXRecorder_20261021_02.mp4 (127.69 seconds), with a full-timeline 1 fps overview and sequential 5 fps cropped contact sheets. The source averages 5.22 encoded frames/sec; this is not a measurement of the game's FPS. The game is embedded as a small landscape image in a portrait recording, limiting fine finger/foot detail. No claim is made of an audio listening/transcription review.

Approximate timeline: 0–3 s launcher/recorder transition; 3–72 s team entrance and line-up; 72–114 s kickoff, controlled movement, attack and turnover; 114–122 s CPU goal card/replay; 122–128 s launcher. Entrance took far longer than its nominal 13 simulation seconds. Players used synchronized-looking running steps during a marching entrance; grounded feet slid relative to travel. The match timer also lagged wall time, suggesting rendering/simulation pressure rather than just an animation-style issue. Recording alone cannot isolate CPU/GPU/recorder load.

## Changes
- Distinct walk (<2.2 m/s), jog and sprint stride/duty/lift, with cadence accounting for the retained 1.35 visual scale. Walking has shorter strides, lower foot lift, upright torso, relaxed elbows, reduced arm swing. Athletes start at independent gait phases.
- Entrance now walks two orderly columns at 1.7 m/s, then uses a broadcast cut to the completed face-to-face line-up at 6.8 s; no diagonal running fan-out. The full presentation remains skippable and lasts 13 presentation seconds.
- Intro and replay are advanced once per rendered frame using measured wall time rather than physics catch-up steps. Focus pause is respected and resume resets the presentation clock. The live match clock remains simulation-based.
- New derived CC0 athlete-mobile.glb: grid clustering with finer head/hand detail, averaged normals and normalized top-four joint weights; preserves the original full-detail asset. 109,064 -> 24,657 body/head triangles (77.4% reduction), six body material splits merged into one because all share the same original kit shader. Original optimizer in tools/optimize-athlete.py.
- Hair and boot cylinders have bounded subdivisions. Bone lookups and pose axes are cached, and redundant pre-IK leg/arm pose writes are avoided.
- Stadium architecture batches by material, reducing hundreds of static stand/aisle/board draws to a handful while retaining all 3,264 spectators. Crowd remains two static colored meshes.

## Evidence and limits
All eleven regression suites passed: gameplay, possession, AI comfort, presentation/audio, practice, replay, team shape/gait, live spacing, intro/stadium, commentary build and natural motion. Native optimized player/stadium preview rendered and was visually inspected without script errors. Grounded-foot residual world displacement per 1/60 s: 1.06 mm at 1.7 m/s, 3.12 mm at 4.4 m/s, 4.62 mm at 6.4 m/s. These are kinematic checks, not motion capture or on-phone visual acceptance.

APK 0.11.1/code21 signature verified, installed over the existing app without clearing data, launched Status: ok on Infinix X6817. Game process log sampled AF_PERF fps=25 memory_mb=109 on Mali-G52 MC2 after startup. This single sample is not sustained match FPS or a before/after benchmark. No Godot SCRIPT ERROR was found in that process log; Android vendor EGL/fbc warnings were present. Full-match comfort, sustained FPS and animation appearance need user acceptance. Existing free anatomical art and procedural animation remain below commercial motion-capture production quality.
