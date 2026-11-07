from pathlib import Path
import hashlib
r=Path(r'D:\football-club-2026');apk=r/'Builds/Android/AgenticFootball-debug.apk'
(r/'docs/BUILD-STATUS.md').write_text(f'''# Android arm-posture build 0.11.2

- Version 0.11.2 / code 22.
- APK: D:/football-club-2026/Builds/Android/AgenticFootball-debug.apk
- Retained: AgenticFootball-0.11.2-debug.apk
- SHA-256: {hashlib.sha256(apk.read_bytes()).hexdigest().upper()}
- Size: {apk.stat().st_size} bytes.

Corrected the persistent forward-hand posture caused by adding elbow rotation to an already-bent rest rig. New anatomical shoulder/elbow/wrist directions place idle hands at the sides and alternate shoulder swings during walk, jog and sprint. Wrist orientation follows the forearm. Kick balance and goalkeeper reach remain separate.

All twelve checks passed: gameplay, possession, AI comfort, presentation/audio, practice, replay, team shape/gait, live spacing, intro/stadium, commentary build, natural motion and full-cycle arm posture. Native final player/stadium preview rendered and visually inspected without script errors. Targeted test confirms hands below elbows at idle, beside torso, and both wrists swinging behind/in front with opposite half-cycle timing.

Clean Android export, signature and code22/version0.11.2 verified. Installed over existing app data and launched Status: ok on USB phone. Installed package version independently confirmed; game process log had no Godot script errors at the time checked. Sustained performance and user animation acceptance remain pending. Previous build 0.11.1 startup sample was 25 FPS; this is not a measurement for 0.11.2. See ARM-POSTURE.md and PHONE-TEST.md.
''')
