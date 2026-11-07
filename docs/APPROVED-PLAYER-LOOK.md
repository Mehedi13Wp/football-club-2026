# Approved player/ball preview applied — 0.9.2

User approved the three-player/ball native 3D preview on 2026-10-21. This release transfers the appearance into production player_visual.gd; it does not load the preview subclasses.

- Player visual scale 1.35 versus previous 1.18, about 14 percent larger. Root height corrected so feet remain near the pitch; marker raised above the head. Gameplay capsule dimensions stay unchanged.
- Ball diameter 36 cm versus previous 30 cm, 20 percent larger. Shared radius propagates to colliders, dribble/reset/release positions and whole-ball goal clearances.
- Original slim black boots, white laces, small dark studs, subtle blue side detail. Actual foot-rest x positions replace incorrect fixed offsets. Geometry merged into a cached shared mesh to avoid multiplying small part draw calls across 22 players.
- Relaxed shoulders, bent elbows, cycle-synchronized counter-swing, modest forward lean and bounded foot-height correction during locomotion. Existing kick/save poses have priority.
- Previous normal/sprint/AI movement settings unchanged.

The approved_group_preview.gd render uses production player_visual.gd and was visually compared with the approval image. This verifies the appearance, not real-phone motion quality. The anatomy model and authored lower-body clips remain the existing free assets; full professional mocap, closed-hand pose refinement and phone performance acceptance are still outside this visual approval.
