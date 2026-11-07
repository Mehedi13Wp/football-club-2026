from pathlib import Path
r=Path(r'D:\football-club-2026')
notes='''# Arm posture correction — 0.11.2

Problem: both hands stayed in front of the body. The MakeHuman-derived rest pose already bends the forearms forward (rest wrist z=0.214 m versus elbow z=0.017 m). The previous fixed negative X elbow rotation added forward bend rather than neutralizing it. A constant rotation offset was not a reliable correction for this rig.

New football_arms.gd measures shoulder/elbow/wrist rest positions, computes anatomical upper/lower arm directions, and converts the desired skeleton-space rotations back through the actual bone hierarchy, including intermediate twist bones. Idle uses near-straight relaxed elbows with hands beside the thighs. Walking has a small shoulder swing and light elbow flex; jogging and sprinting increase swing and bend. Left/right arms alternate by half a cycle and oppose the leg cycle. Wrist orientation follows the forearm, avoiding the previous palm-up reach. Kicks use a balance pose; keeper save retains its separate reach.

The full-cycle arm test checks idle hands below elbows and beside torso, no torso crossing, both wrists reaching in front and behind the body, and opposing half-cycle timing across walk/jog/sprint. Measured idle wrist y=0.896 m versus elbow y=1.169 m; wrist z=0.051 m. Wrist z ranges: walk -0.058..0.251 m; jog -0.127..0.410 m; sprint -0.159..0.442 m, identical mirrored ranges for both sides. Actual native 3D preview visually inspected: relaxed arms and alternating poses, no script errors. These checks establish pose direction and cycle behavior, not motion-capture-quality acceptance.
'''
(r/'docs/ARM-POSTURE.md').write_text(notes)
p=r/'README.md';p.write_text(p.read_text()+'\n## Arm posture 0.11.2\nReplaced fixed elbow rotations with an anatomical shoulder/elbow/wrist solution. Idle hands rest beside the body; walking/jogging/sprint use opposing arm swings. See docs/ARM-POSTURE.md for cause, measurements and verification.\n')
p=r/'docs/PHONE-TEST.md';p.write_text(p.read_text()+'\n## 0.11.2 arm acceptance\nCheck idle and walking with hands beside the torso, then jogging/sprint with alternating front/back arms. Turn 90/180 degrees and release the joystick. Watch from both camera modes and the entrance. Keeper saves should still reach for the ball and kicking should retain balance.\n')
for path in [r/'tools/fix-arms.py',r/'tests/arm_probe.gd']:
 if path.exists():path.unlink()
