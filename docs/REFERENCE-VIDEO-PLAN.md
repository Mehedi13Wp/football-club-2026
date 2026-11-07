> Scope update2026-10-21: user changed the target to11v11. Current implementation uses22 players and105x68 pitch; the earlier5v5 planning notes below are historical.

# Reference video review and implementation plan
Date: 2026-10-21 (Asia/Dhaka)

## Scope and evidence
User reference: VN20261021_001024.mp4, 40.23 seconds, 416x960, 30fps, AAC stereo audio track. Gameplay is a landscape strip inside a portrait recording with large black borders. Reviewed 80 cropped images sampled at half-second intervals across the clip. This is visual sequence analysis, not a full-speed audiovisual review. Audio content/wording and exact touch latency are unverified. Small source resolution prevents reliable facial-detail, exact ball-contact and fine animation analysis. Do not present inferred engine internals as observed facts.

Preserve the user's established 5v5 format: one goalkeeper and four outfield players per side, one user-controlled player and remaining players controlled by AI. The reference depicts a larger full-pitch match; this does not authorize switching our game to 11v11. Different original jerseys, players, team identity and stadium branding. Football League branding is visible in the clip; do not label this supplied video as confirmed FC Mobile/eFootball.

## Timestamped visual notes
- 0-2s: right-side goal, net, penalty area and keeper visible. Elevated sideline view, lateral attack direction on screen. Camera follows the developing play away from goal.
- 2-12s: midfield play. Selected player has overhead turquoise triangle, ground ring and name label. Multiple teammates and opponents remain visible. Right controls alternate between attacking labels (SHOOT, THROUGH, PASS, SPRINT & SKILL) and defending labels (SLIDE, PRESS, SWITCH, SPRINT).
- 12-24s: midfield movement, changing selected players/possession context. Teammates occupy separated lanes while opponents approach. Camera pans along the pitch. Exact pass-assist, auto-switch and AI decision rules cannot be proven from images.
- 24-30s: play progresses toward left penalty area. Goal and keeper enter the view as the attack approaches. Selected player remains distinguishable.
- 30-35.5s: penalty-area attack with nearby defenders and keeper; goal/net remains readable. Exact shot input timing, power, save mechanics and ball trajectory require further dynamic review.
- Around 36s: goal presentation replaces active controls, with scorer/team banner and card.
- 37-40s: closer celebration camera and several celebrating players, opponent reactions; skip control visible. Footage ends before return-to-kickoff behavior can be confirmed.
- Throughout: grass mowing bands, pitch markings, stadium stands/crowd, bright advertising boards, player shadows, compact score/time strip and pause icon.

## Current-project gaps confirmed in code
scripts/training.gd currently combines match rules, team decisions, possession-like ball nudging, goals, camera and UI.
- Default camera uses a rear close-follow offset, so it crops useful pitch/goal context.
- Goals consist of posts/crossbar with no net.
- Ball control chooses the nearest actor each tick, with no persistent owner or first-touch/contested/released states.
- Shots aim at fixed goal center; passing selects a teammate with a simple distance/forward cost.
- AI mainly chases or offsets its home location; no explicit attack/support/mark/cover states.
- Fixed SHOOT/PASS/SWITCH controls have no defensive context, sprint or charge feedback.
- Out-of-play and goals reset to the same kickoff arrangement; no normal restart rules.
- Player motion remains procedural on an adult base with approximate clothing.
- Existing tests prove selected code paths, not that the game feels correct on a phone. User feedback overrides any claim that passing automated checks means acceptable gameplay.

## Ordered milestones and acceptance criteria
### 1. Readable playable pitch and camera
Extract a broadcast camera controller and goal/pitch scene. Retain world-space pitch orientation but project it as lateral play. Smoothly track ball plus active play, with look-ahead and boundary constraints. Add goal depth, back/side nets and collision containment.
Acceptance: landscape screenshots at midfield, both wings and both penalty areas; selected player and ball readable; attacking goal and keeper visible during either penalty-area approach; no camera flip or touch UI covering essential play. Both goals need not be visible at once during midfield play.

### 2. Ball possession, input and actions
Introduce explicit free/controlled/receiving/released/contested ball states. Consistent control radii and heights, first touch, directional dribble touches and release cooldown. Joystick direction transformed through camera axes. Directional pass targeting and receiver selection, shot aim/power feedback, sprint, deliberate player switching. Defensive buttons when not in possession; implement tackle/press rather than label-only changes.
Acceptance: joystick held while passing/shooting works; receiver can collect a pass; possession changes once on a legal steal; no snapping ownership every frame; input remains correct after switching and pause/resume; no shot from far outside control range.

### 3. Functional 5v5 teams and keeper
Separate attack, support, defend, mark, recover and keeper states. One primary challenger; other players hold useful passing lanes and cover. Keeper tracks angle, comes out within limits, saves/holds/parries and restarts.
Acceptance: reproducible attack/pass/interception/defensive recovery/keeper-save scenarios for both sides; players do not all chase the ball or collide indefinitely; user controls only their own side.

### 4. Complete match loop
Kickoff, in-play, goal celebration, restart and full-time states; exactly one score per goal. Add appropriate throw-in/corner/goal-kick handling for the selected 5v5 rules. Scorer banner and short skip-able celebration. Maintain a single authoritative event stream for score, UI and commentary.
Acceptance: goals at both ends, post/bar misses, ball wholly crossing line, each out-of-play type and full-time/restart tested; input disabled only during intended stoppages and restored afterward. Fouls/offside/halves require a defined rules choice; they are not established by this short clip.

### 5. Original adult player art and animation
Use a properly optimized football character with actual fitted kit, boots, distinct face/hair options and authored idle/walk/run/sprint/turn/receive/pass/shoot/tackle/save/celebration clips. Retarget and blend locomotion. Match foot contact and action events. Original shirts/team names/branding rather than the reference game's assets.
Acceptance: close front/back/side views, animation contact review, kit deformation checks and four representative match views. Set the mobile mesh/texture budget from profiling, rather than keeping ten high-poly source bodies.

### 6. Presentation and English audio
Compact scoreboard, player identifiers, context controls, pause/settings, goal presentation and readable touch targets at phone aspect ratio. Stadium lighting, grass and crowd assets scaled to device. Record or license English commentary variations and trigger them from confirmed match events with priorities and cooldowns.
Acceptance: no overlapping/stale narration, correct team/goal/time events, mute and focus behavior; explicitly distinguish recorded lines from synthetic placeholders. The uploaded clip's audio has not yet been assessed.

### 7. Phone release gate
Profile on the actual Infinix phone. Target sustained 30fps as the initial baseline with adjustable quality, frame-time and memory logging, rig/mesh LOD and texture limits. Run a continuous 10-minute device session, check heat, crashes, touch responsiveness and audio sync. Inspect adb crash logs and record device gameplay for comparison against the supplied reference.
Acceptance: all earlier scenarios work on phone; no major input/camera/scoring defect; performance report and known issues accompany the APK. Publish source/check evidence on codex/fresh-godot-3 and existing PR. Keep the previous working APK before replacement. Work/downloads/build caches stay on D:.

## Delivery policy for this revision
This document is planning only; no gameplay code or installed APK changed during reference review. Next implementation starts with milestones 1-3, producing a playable match slice before further cosmetic-only APK iterations. Do not label the game final/pro-level solely because export/tests pass. Do not promise exact commercial-game parity or an unsupported completion date.

