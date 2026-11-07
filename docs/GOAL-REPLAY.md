# Goal replay and broadcast presentation — 0.9.0

## Behaviour
A goal increments the score once and starts the existing goal audio. The match clock and live simulation stop. A short goal card precedes an elevated replay at 0.72 speed. Skip or automatic completion restores actor collision layers, resets the ball/formations and starts kickoff. All controls are released before and after replay. Focus loss pauses playback; restart cancels it and clears history. No phone connection is required to build this feature.

## Recording
The match records up to 66 recent samples at 15 Hz: ball position and each of 22 actors' position, facing, motion, heading, kick timing and gait phase. Interpolated positions reproduce the actual buildup; limb animation is reconstructed rather than captured as a video or an exact skeletal recording. A goal with little prior history has a short replay. Data remains in memory and is discarded on reset. Saved video export and multiple replay angles are outside this update.

## Presentation
Team/score/time panels replace the long legacy HUD line. Score and clock use labels; full time displays FT. Goal banner, replay badge and skip control are original UI. The minimap remains removed and thumb buttons remain at the bottom. Extra match menus hide while the replay is active.

Player art remains the existing CC0 adult rig with original jersey fabric pattern, crest, procedural shirt numbers, blended garment expansion, varied skin/hair, contrasting shorts, socks and cleats. Blue faces a dark CPU kit. Brighter ambient lighting makes the existing geometry easier to see; it does not establish Football League-level model or animation quality. No assets from that reference screenshot or the uncertain FootballOnline animation set were copied.

## Verification
Existing five regression suites passed for replay integration. Dedicated replay test passed after the final scoreboard/menu changes: goal trigger, score once, frozen clock, recorded buildup, focus pause, skip, automatic completion, collision/input restoration, kickoff, restart and bounded history. A test helper initially conflicted with Godot seed(); renamed and rerun successfully. Player/scoreboard, goal card and replay previews rendered; visual review led to garment-edge and scoreboard text refinements. Real-phone sustained performance and user acceptance remain pending.
