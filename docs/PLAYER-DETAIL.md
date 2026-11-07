# Player detail update — 0.14.2

Uses the existing free Innerscene/MakeHuman athlete and the approved skeleton, movement and scale. No new commercial character or motion-capture pack was purchased.

## Visible changes

- Short-sleeve kit boundaries, collar/cuffs, broad fabric panels, original small crest and Barlow Condensed shirt/short numbers. High-frequency stripes/fabric noise removed.
- Kit coordinates are encoded from the rest mesh so patterns do not slide when arms move. Nearby decimation splits share positions, normals and normalized skin weights to close visible seams.
- Close camera views use a shared face extracted from the original higher-detail CC0 mesh, with corrected eye/iris, eyebrow/lip shading and scalp-following hair variants. The optimized body remains in use.
- A hysteretic face LOD enables below 13 m and disables above 15 m; it checks every 0.2 seconds. Far match cameras use the low-detail head. Shared source/processed mesh caches avoid rebuilding geometry for each player. Added detail increases close-view triangle cost; sustained phone performance still needs user testing.
- Existing black boot shape retained with a slightly less matte upper. Player scale 1.35, ball radius 0.153 m, skeleton, gait, running speed and gameplay logic unchanged.

Native front/back/face previews are actual Godot renders. This is a refinement of a free base character, not a scanned professional footballer or commercial-game art replacement.

## Other requested behaviour

EDIT CLUB opens the existing club name/kit editor. First-time users save their club name before Home; their initial 2M grant is retained. Renaming preserves the current balance and cannot trigger another starter award. Transfers/Buy Players remains Coming Soon.

The selected 12-second Energetic Electro excerpt now loops through pregame menus until PLAY MATCH (or another match/training launch). Launch stops it before loading. Sound, Skip Music and focus pause continue to work. Match loading is never delayed for the soundtrack.

Face lighting: a small face-only fill (5.5% of skin albedo at the front) lifts dark facial areas without adding per-player dynamic lights or altering the pitch lighting. Native GLES2 preview inspected after this change.


0.14.3 packaging correction: the original face source had been excluded by pre-existing export filters. It is now included in both presets, with an APK resource guard and a tested mobile-head fallback if unavailable. This corrects the first failed 0.14.2 phone launch; desktop-only previews did not expose the missing package asset.
