# PlayerPreview milestone

Phone extension: the owner subsequently approved a development-only Home button and Back to Home navigation, plus APK0.14.5/code46. See PHONE-PREVIEW.md for current build/installation status. The original isolated milestone and its checks are recorded below.


Branch: codex/mobile-visual-upgrade, based on working revision 88e28bad.

Open scenes/PlayerPreview.tscn in Godot 3.6.3 and press F6 (Run Current Scene). The normal project main scene stays Home. Alternative command: Godot_v3.6.3-stable_win64.exe --path D:/football-club-2026 res://scenes/PlayerPreview.tscn --video-driver GLES2.

Front/Side/Back buttons or keys 1/2/3 select fixed studio cameras. I/J/S/T select Idle/Jog/Sprint/Turn. Space pauses/resumes for pose inspection. Selecting a motion resumes playback and restores the canonical heading. View changes preserve motion and paused state. Turn uses jogging with a changing heading; all motion is in place, without actor physics.

The scene directly reuses player_visual.gd, its existing athlete-mobile.glb (163 bones), jersey, hair and boots, plus football_gait.gd and the existing 4.4/6.4 m/s gait settings. Scale remains uniformly 1.35 with no bone rest-pose or GLB edits. All animation is explicitly labelled PROCEDURAL PLACEHOLDER - NOT CAPTURED ANIMATION. This milestone does not add authored or captured animation.

Only the preview camera and preview UI are new. Match/keeper/AI/physics/control/camera scripts, project settings, assets and export presets are unchanged. No download, APK or AAB is produced. Preview screenshots/logs are local ignored Logs artifacts.

Automated native-render check: run Godot 3.6.3 with --path D:/football-club-2026 --video-driver GLES2 --no-window --script res://tests/player_preview_test.gd. The test requires PLAYER_PREVIEW_PASS and checks rig/rest transforms, proportions, boots/kit, real button callbacks, movement states, turn, pause and full-body framing for each view. Screenshot evidence is saved under Logs/player-preview-*.png.

## Completed verification

Godot 3.6.3.stable.official / GLES2 (Intel HD Graphics) rendered all 12 view/motion combinations and returned PLAYER_PREVIEW_PASS, exit code0, with no engine/script errors. The test verified all163 bone names, parents and rest transforms against the original GLB, both boots, jersey material, uniform scale, gait states/speeds, changing turn heading, pause/resume, invalid-selection handling and full-body framing clear of preview UI. Front idle, side sprint and back jog captures were visually inspected.

A before/after SHA256 comparison of69 existing script/scene/asset/project/export files found no changes. Only scenes/PlayerPreview.tscn and scripts/player_preview.gd were added to the runtime directories. tests/player_preview_test.gd and this document are the other new source files. No APK/AAB build or asset download was performed.

Native test output: Logs/player-preview-test.log and Logs/player-preview-test-errors.log. This is a desktop presentation milestone, not phone-performance certification or authored animation.
