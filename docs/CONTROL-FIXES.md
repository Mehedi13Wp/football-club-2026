# Control reliability -0.8.1

## Intended user behaviour
- Hold the left stick to move; SPRINT is independent.
- Sliding a right-thumb touch from SPRINT onto PASS or SHOOT triggers that action once when entering its zone; movement stays held.
- Pass while controlling a reachable ball. Stick direction weights teammate choice; blocked/very long options are penalized or excluded.
- The passer remains selected while the receiver runs to collect. On controlled reception, the human switches to the own-team ball winner.
- A brief input buffer accepts near-ball timing, expires after0.25s, and clears across focus/defensive transitions.
- A kick exits ahead of its travel direction, preventing the shooter's body from blocking a backward-facing release.

## Tests
Added actual sprint-distance comparison and end-to-end touch/action tests, not only signal flags. Final on-phone gesture testing remains required; the user reported failures in both MATCH and PLAYER LAB. No claim that every comfort issue is solved.


## 0.8.2 — idle assistance and clear controls
- Match: after 1.5 seconds without held controls, selected player uses the same tactical AI as teammates. Touch, action buttons or keyboard movement immediately restore manual play. Holding a neutral joystick retains manual control. Kickoff/reset and focus loss reset the idle timer.
- AI carries forward, plays clear progressive passes, passes under pressure and shoots inside 18 metres when in a central lane. Intended receivers chase the pass.
- Action buttons use smaller translucent faces, colored outlines, larger centered labels and held feedback; forgiving touch areas and independent fingers remain intact. Shared styling also applies to Player Lab. Idle team AI is a match feature.
- Camera tracks the active-play centroid with a slight vertical offset to keep action above the controls; goalmouth framing remains covered by regression tests.
- This is an incremental prototype update, not Football League visual parity. Phone touch comfort and sustained performance still require hands-on validation.


## 0.8.4 — lower controls and larger players
Joystick moved to (175,610), with radius 80 so the fully displaced knob stays within the 720px logical viewport. Sprint (840,640), pass (990,640), shoot (1160,635) and switch (1160,500) are nearer the lower/right edges. Visible faces and touch regions move together; action dispatch uses the same hit-test result. Hit areas stay separate and within the viewport. Match status/captions moved into the free lower center.

All player visuals scale by 1.18 with a vertical correction to keep boots grounded; selection arrows move above the taller model. Shared actor/controller changes apply to Match and Player Lab. Existing gameplay physics dimensions are retained.

Updated touch fixtures cover the new coordinates including scaled UI and sprint-to-action slides. All five test suites passed; both goal-end previews rendered and north preview inspected for lower placement and no control clipping.


## 0.9.1 — larger ball and calmer movement
User normal pace reduced from 6.2 to 4.4 m/s, sprint from 7.4 to 6.4 m/s. This is roughly 29 percent slower normal movement and a 45 percent held-sprint boost. AI outfield pace 4.3, keeper 4.0. Authored locomotion playback scales with movement speed and sprint still selects its dedicated clip. Teammate lead and pursuit estimates use the lower pace.

Ball radius increased from 0.12 to 0.15 m in shared configuration, matching mesh/collider in Match and Lab. Dribble/reset centers and kick clearance height raised accordingly. Goal planes derive from the new radius and post/bar inner clearances; updated boundary checks still require the full ball through the goal. No phone installation until the user connects for testing.


## 0.9.2 — approved look applied
Visual player scale increases from 1.18 to 1.35 with corrected root height and selection-arrow placement. Ball radius increases 0.15 to 0.18 m; Match/Lab mesh, collision, floor/dribble/release positions and goal boundaries use shared configuration. Existing slower movement and held Sprint remain unchanged.

Original slim boots replace the old bulbous geometry. Foot rest anchors are approximately x=+/-0.2025 m; the former fixed +/-0.095 m placement was misaligned. New boots align to each bone's measured rest position, and their geometry is merged and shared. Running shoulder/elbow posture and cycle-synchronized arm swing follow the approved preview; foot-height adjustment is bounded and excludes kicks/saves.
