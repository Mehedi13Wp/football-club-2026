# Gameplay reference review and corrections — 0.10.0

## Public references inspected
- Football League 2026 official Play listing: https://play.google.com/store/apps/details?id=com.football.soccer.league . Confirms the intended mobile football reference and high-level control/tactics features; it does not expose its AI implementation.
- EA FIFA Mobile button-control guide (historical guide): https://www.ea.com/ea-originals/news/gameplay-guide-button-controls . Aim-directed ground passes, receiver selection and through-pass concepts.
- Konami eFootball commands guide (historical 2022 guide): https://www.konami.com/efootball/en/page/new_controls . Dribble rhythm/acceleration and different passing/defending actions.

These are design references. No proprietary APK code/assets were extracted, no reference game was directly played by this agent, and the changes below are original implementation rather than claims about those games' internal AI.

## Defects found and corrected
Cover previously followed another opponent's continuously changing position toward the goal. Both teams therefore fed each other's movement back into the next cover target, losing formation width over time. New anchors depend on role, home lane, ball position and possession phase. Local marking contributes only 20 percent of a cover target; one primary presser has hysteresis, others hold cover. Support players keep width and offer distinct forward/backward passing positions. Teammate separation acts within 2.5 m, and arrival slows near a target.

Actor movement previously switched velocity immediately. It now accelerates toward the requested velocity, brakes on release, and uses actual velocity for heading and animation. Maximum normal/sprint speed remains 4.4/6.4 m/s.

Generic lower-body retargeting did not match stride to world speed. New football_gait.gd uses original analytic two-bone IK. Each foot alternates stance and swing; a planted foot retreats against body movement while its sole stays level, step cadence follows actual speed, and jogging/sprinting use different reach/lift. Running hands are less spread and joint data is cached. This is a procedural gait, not professional mocap.

## Evidence
Six existing gameplay/input/camera/AI/audio/Lab/replay suites passed with the core changes. Updated movement regression measures sustained normal versus sprint displacement and braking to rest. Additional team_shape_test covers four 45-second scenarios, including recovery from a forced cluster: final width 41.4–49.0 m, max two teammates within five metres of the ball, at most one primary presser, and ordered defence/midfield/attack lines. It also verifies a planted ankle stays near contact height and travels backwards in stance. These formation scenarios integrate steering numerically and do not model collisions.

A separate live_spacing_test runs the actual match/ball physics for 35 simulated seconds, at six-times time scale with actor render animation disabled. Clock reached 145.08 seconds remaining; minimum team width 43.11 m, maximum one teammate per side inside five metres of the ball across 542 samples. Replay is skipped automatically in this test. This establishes a bounded desktop scenario, not phone frame rate or every possible match situation.

Production gait group preview rendered and visually inspected. All eight check cases passed individually; final live case rerun after the cached hand-pose refinement. Real phone running appearance, player input comfort, extended match balance and thermal performance remain user acceptance tasks. Previous 36 cm ball, larger visuals, aligned slim boots, goal replay and broadcast scoreboard remain.
