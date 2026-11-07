# Stadium, pre-match presentation and voice — 0.11.0

## User-visible changes
- Original four-sided stadium: nine-tier stands, stairs, roof, supports, light panels, LED-style perimeter strips, entrance tunnel and walkway.
- 3,264 low-poly seated spectators with separate body/head colors. The initial MultiMesh approach was too slow on the desktop GLES2 driver, so both crowd parts are combined into two static meshes. This keeps audience visible without thousands of per-instance calls. It is procedural audience art, not photoreal crowd or a licensed commercial stadium.
- Close camera changes from (26,23,0)/44 degrees to (24,21,0)/42 degrees to enlarge player appearance while preserving goal framing. Tactical view remains broad. Approved 1.35 player geometry and 36 cm ball retained.
- At match launch/restart, 22 players enter from the sideline tunnel in two columns over about 9.8 seconds, then line up as two facing rows until 13 seconds. Skip is available. Timer/ball live simulation wait; normal controls/formation/collisions return at kickoff. Focus loss pauses the presentation.

## Commentary defect
Dark CPU kits replaced red earlier, but the WAV dialogue still said Red. Four original synthetic English WAV clips (kickoff, shot_red, goal_red, win_red) and line captions were regenerated for Black. Internal IDs remain unchanged to preserve cue routing; they are not spoken. Human licensed goal call still overrides both goal cues. Tools/update-team-commentary.ps1 reproduces the four 16 kHz PCM clips using Windows speech. No paid voice service or cloned voice used. Kickoff welcome and whistle now wait for presentation completion.

## Validation and limitations
Entrance test covers initial presentation, 22 final lineup positions/opposite facing, frozen match clock/ball, pause/resume, skip, automatic completion, restart, restored collision/formations and audience presence. Existing gameplay suites explicitly skip intro to isolate gameplay behavior. Logic suites disable rendering; separate native screenshots render the lineup and stadium match view. Early concurrent render checks timed out on the old desktop driver; crowd geometry was merged and sequential preview completed. These desktop checks do not establish phone FPS, photoreal art quality or user acceptance.
