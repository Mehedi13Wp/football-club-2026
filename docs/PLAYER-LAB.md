# Free-only player and stadium study

User chose free assets only. No purchases, subscriptions or paid packs were acquired. The existing11v11 match remains the main scene; PLAYER LAB opens a separate one-player practice scene and MATCH returns.

## Implemented and reviewable
Original tiered stands, aisles, roof/supports, batched crowd silhouettes, grass shader, pitch markings and a practice goal. Current adult player remains temporary. Free CC0 authored idle/jog/sprint lower-body motion retargeted from Quaternius Standard; upper body and pass/shot are still procedural. Directional pass, shot, ball reset and focus pause/resume. Goal practice currently has visual goal framing rather than a complete scoring/keeper/rules system.

## Asset audit
- Quaternius Universal Base Characters Standard: CC0 confirmed in downloaded license.122MB archive. glTF import completed in Godot3 after two missing exported normal-map aliases were corrected locally. Free contents are superhero-proportion bases, not the paid regular body; not substituted into the game. No bundled animations.
- Quaternius Universal Animation Library Standard: CC0 confirmed in archive.43 actual clips including idle/jog/sprint; no football pass/shoot/keeper clips. Three locomotion clips sampled into a41KB JSON for this lab. Football actions are still work.
- Existing Innerscene/MakeHuman CC0 adult remains the temporary visual.
- Kenney was considered, but blocky/stylized packs are not accepted as matching the supplied realistic target.
- Paid candidates researched before the free-only choice are excluded:3DExport animated soccer pack listed$20 but available-format table.uasset conflicts with FBX description; no purchase recommendation made. Fab rigged player has no verified price/license or included animation set in the inspected page.

## Validation and limits
Practice controls and authored jog/sprint selection passed with clean logs; rendered stadium/retargeted pose inspected. New scene does not establish full Football League-quality art or motion. Full-body fitted clothing, realistic crowd/stadium assets, football-specific motion and professional recorded commentary remain unresolved under the free-only requirement.

Sources: https://quaternius.com/packs/universalbasecharacters.html and https://quaternius.com/packs/universalanimationlibrary.html. See THIRD-PARTY-ASSETS.md for exact license provenance.


0.10.0 update: production running now uses scripts/football_gait.gd (original speed-matched two-bone IK) in both Match and Lab. The earlier Quaternius retargeting study is retained as historical source but no longer drives live player legs. Preview and asset findings above describe their original milestone.
