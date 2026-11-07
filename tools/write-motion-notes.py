from pathlib import Path
r=Path(r'D:\football-club-2026')
notes='''# Full recording review and movement update — 0.11.1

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
'''
(r/'docs/MOTION-VIDEO-REVIEW.md').write_text(notes)
p=r/'README.md';s=p.read_text();s+='\n## Movement review 0.11.1\nWalking/jogging/sprint cadence accounts for player scale, entrance walks at 1.7 m/s before a broadcast line-up cut, and intro/replay durations follow presentation wall time. The free player mesh now uses 24,657 triangles and stadium architecture batches by material. Eleven checks passed. Installed and launched on Infinix X6817; startup log sampled 25 FPS, not sustained-match certification. See docs/MOTION-VIDEO-REVIEW.md.\n';p.write_text(s)
p=r/'docs/THIRD-PARTY-ASSETS.md';s=p.read_text();s+='\n## Mobile athlete derivative (0.11.1)\n`assets/players/adult/athlete-mobile.glb` is an optimized derivative of the existing CC0 Innerscene/MakeHuman athlete. Original license/provenance above applies. Generated locally with tools/optimize-athlete.py by vertex clustering, skin-weight averaging and kit surface merging; original athlete.glb retained for editing. No paid or newly unverified assets added.\n';p.write_text(s)
p=r/'docs/PHONE-TEST.md';s=p.read_text();s+='\n## 0.11.1 movement acceptance\nInstalled code21 successfully. Check that the entrance walks naturally in two columns and finishes in about 13 visible seconds (or Skip), teams face one another, then controls resume. Test gentle joystick movement, full normal speed, sprint, stopping and turns. Watch for foot sliding, knee snapping, stiff arms and hitches when all players/audience appear. Try a goal and verify replay ends normally with kickoff; focus loss/resume must pause the presentation. Startup log sampled 25 FPS on Infinix X6817; sustained performance is still pending.\n';p.write_text(s)
apk=r/'Builds/Android/AgenticFootball-debug.apk'
import hashlib
status=f'''# Android review build 0.11.1

- Version 0.11.1 / code 21.
- APK: D:/football-club-2026/Builds/Android/AgenticFootball-debug.apk
- Retained: AgenticFootball-0.11.1-debug.apk
- SHA-256: {hashlib.sha256(apk.read_bytes()).hexdigest().upper()}
- Size: {apk.stat().st_size} bytes.

Walking/jogging/sprint stride and arm posture improved; visual scale accounted for in grounded-foot timing. Entrance uses 1.7 m/s walking columns and a broadcast line-up cut. Intro/replay wall-time playback prevents prolonged physics catch-up slow motion. Player triangles reduced 77.4% to 24,657; kit surfaces merged, accessory detail bounded, pose transforms cached, static stadium architecture batched. Audience and approved player/ball sizes retained.

All eleven checks passed, including foot contact and mesh budget. Actual optimized player/stadium render inspected. Clean Android export, signature and code21/version0.11.1 verified. Installed over existing app and launched Status: ok. Phone startup game log sampled 25 FPS / 109 MB on Mali-G52 MC2, without Godot script errors; not sustained-match acceptance. User visual/comfort testing remains pending. See MOTION-VIDEO-REVIEW.md for full recording observations, precise changes and limits.
'''
(r/'docs/BUILD-STATUS.md').write_text(status)
for name in ['improve-motion.py','presentation-clock-fix.py','optimize-presentation.py','merge-player-surfaces.py']:
 p=r/'tools'/name
 if p.exists():p.unlink()
