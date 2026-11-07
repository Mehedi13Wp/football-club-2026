# Development phone preview update

Branch: codex/mobile-visual-upgrade. This follows the isolated PlayerPreview milestone at commit63d5bf0 after the owner approved testing it in the development phone app. No new professional character/animation asset has been added; movement remains the existing procedural placeholder.

## Behaviour

Development/editor Home has a PLAYER PREVIEW button beside Match Setup. It stops menu music/hero updates and opens the existing PlayerPreview scene through a deferred scene change. Preview has BACK TO HOME, which returns without saving or modifying club/coin state. Front/Side/Back, Idle/Jog/Sprint/Turn and Pause/Resume remain available. The Home entry point is guarded by development/editor feature tags and is not enabled in a normal Play release.

Only club_home.gd, player_preview.gd and the Android development version settings changed at runtime. The Google Play preset, match/keeper/AI/physics, existing cameras/controls, rig, models and animation implementation are unchanged, verified by hashes. Phone keeps the same com.agenticfootball.game.dev package and debug key for a data-preserving install -r; no extra app or uninstall is required.

## APK and checks

Version0.14.5/code46. APK: Builds/Android/Agenting-Football-0.14.5-debug.apk (also copied to the standard Agenting-Football-debug.apk installer path). Size: 33,982,273 bytes. SHA256: 2126F6E4B22D8D0D03C2D9762F9A02D456E534F1D86A1B19D1FE4AE5FD28355F.

Godot3.6.3/GLES2 checks passed: player_preview_navigation_test.gd (real Home/Preview/Home button callbacks and full saved-profile preservation); player_preview_test.gd (all12 rendered view/motion combinations and original rig checks); existing club_match_test.gd (real Home-to-match launch/result integration). APK export/signature and required player/music import checks passed. Preview scene/controller export payloads and development feature were verified inside the APK. aapt confirms correct package/label/version.

USB installation completed after reconnection: adb install -r returned Success, launch Status: ok, and dumpsys confirms0.14.5/code46 on Infinix X6817. A verified private pre-upgrade data archive is under ignored Saves/phone-backups. The club save hash was byte-identical immediately after upgrade, and only com.agenticfootball.game.dev remains installed. Actual screenshot shows the normal match running; the owner was playing, so no taps were injected to interrupt it. Preview navigation passed native desktop tests and is packaged, but on-phone Preview button/view acceptance remains for the owner. Sampled phone logs show the previously observed non-fatal is_inside_tree scene-transition engine message and one24FPS/181MB sample; no script exception or fatal crash was found in that sample. This is not sustained performance certification. No AAB was built or uploaded; the owner will request it after further updates.

## Acceptance on phone

Connect/unlock and authorize USB debugging. Run tools/install-usb.ps1 to upgrade the existing development app. Verify Home > PLAYER PREVIEW, all three views, all four motion modes, Pause/Resume and BACK TO HOME. Confirm the club name and coins survive. Return to normal PLAY MATCH and verify joystick/actions/switching remain unchanged.

## Later USB update0.14.6

0.14.6/code48 changes Home to the selected Red Club Hub and moves PLAYER PREVIEW to the right utility column. See RED-CLUB-HUB.md for subsequent match exit, camera, stadium and scale work. 0.14.6/code48 is now installed and launched on the same phone, with unchanged pre-launch club-save hash and verified Home screenshot. Match feel and Preview acceptance remain for the owner.
