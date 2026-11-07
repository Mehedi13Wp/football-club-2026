# Football Club 2026 — Play testing delivery 0.14.7

Owner requested this signed AAB for manual upload. File: Builds/Android/Football-Club-2026-0.14.7-play.aab; package com.agenticfootball.game; version0.14.7/code50; target API36/min21; 32,911,203 bytes.
SHA256: afb979dea20e80f8681e02b96ef914779003c6cc9a255eb1c2dc8eeca16cb8a5.

The separate Agenting Football development app (com.agenticfootball.game.dev) was last verified installed at 0.14.6/code48. This new Play AAB has not been installed on the phone or uploaded to Play Console. Do not uninstall that development app; its local progress is separate from Play.

## This release

Approved cinematic charcoal/red Home with original fictional-player menu illustration, original native icons and working existing actions. No celebrity portraits, kit logos or copied commercial-game assets are shipped. Transfers remains disabled Coming Soon; release hides the development Player Preview entry. The illustration is menu artwork, not a replacement 3D model.

Privacy is available offline in Home/Settings and online at https://mehedi13wp.github.io/football-club-2026/privacy-policy.html . Existing public policy verified HTTP200; support uses the developer's public GitHub issue page. No account, ads, analytics, IAP or permissions added.

Existing match logic, goalkeepers, AI, physics, player rigs, ball/player sizes, pitch, match cameras and controls are unchanged from the prior working source. All baseline runtime/gameplay file hashes except club_home.gd are identical.

## Verification

- Godot3.6.3/GLES2: red_club_hub_test, player_preview_navigation_test, release_home_test pass. Release fixture checks actual release Home path and Privacy navigation. Affected match_leave, prematch_music, club_flow, coin_economy and club_match tests pass. Earlier 23 gameplay checks passed for the unchanged match source.
- Existing upload-key jarsigner signature verified. Google bundletool1.18.3 validate passed. Manifest correct label/package/version, targetAPI36, min21, no debuggable/testOnly or uses-permission declarations.
- Required original/mobile GLBs, kit shader, music, cinematic Home import payload and bundled privacy included. Celebrity portraits, private keys, saves, tests and debug tools excluded.
- Delivery generation produced89 APKs and the install-time asset pack; AAB-derived base label/version verified. All4 ARM64 library delivery entries pass16 KB ELF alignment; both uncompressed entries also pass16 KB ZIP alignment. These are static/delivery checks, not a 16 KB device gameplay benchmark.
- Store pack includes4 genuine native FullHD screenshots,512px RGBA icon and1024x500 RGB banner; dimensions, alpha format and size verified and visually inspected.

## Manual handoff

Use Testing > Closed testing for the account's closed-test requirement, if applicable. Upload this AAB manually and enrol in Play App Signing with the preserved upload certificate. Complete actual Console data safety (no developer collection/sharing), audience13+, content rating, ads(no), privacy and listing declarations honestly. No Console login/access is required by Codex and no upload has been made.

Store copy and instructions: docs/store/. Generated upload pack: Builds/PlayStore/Football-Club-2026-0.14.7/ . Store contact email must be the owner's working public support address; it has not been invented.

Keep the existing upload key/password private and backed up separately. Increment Play versionCode on each future upload. Rebuild with tools/build-play.ps1 and validate delivery with tools/check-play-delivery.py. Existing development preset is intentionally still0.14.6/code48; request a new USB build separately when wanted.

Remaining acceptance: owner testing of this release via Play, supported-device performance and Console review. These checks do not guarantee commercial visual quality or approval.


## Historical build notes (superseded)

# Current release: Football Club 2026 0.14.4

Final signed Play testing AAB: Builds/Android/Football-Club-2026-0.14.4-play.aab, code45, 31,417,909 bytes. SHA256 855FE15189F6F0107F62D0483098EB8BEE37EE0E6F8680BE12C82CFFA8A7805E. Signature, bundle validation, required resources, manifest, delivery APK label and 16 KB ELF/ZIP checks passed. See PLAY-TESTING.md. File retained locally until the owner requests handoff; no upload performed.

Only Agenting Football 0.14.4/code44 (com.agenticfootball.game.dev) remains installed on the phone, opened successfully. The old Godot app was backed up before removal; the legacy prototype was removed with local data retained. Development progress was untouched. The final FC icon/name is in Play source; the earlier installed development APK retains its GF icon. Both existing Home/club-to-match checks passed. Gameplay was unchanged by branding.

## Previous release evidence

# Review update: 0.14.3


Android APK 0.14.3/code42, package com.agenticfootball.game. Includes all requested 0.14.2 player detail, face lighting, Edit Club and loop-until-Play music changes, plus a phone-discovered export fix.

The first 0.14.2 USB launch exposed an older export exclusion for athlete.glb, which the new detailed face needs. Desktop previews/tests could access that resource, so they had passed. Both Android and future Google Play presets now include it. A build-time APK guard requires each player/music import descriptor and its referenced payload, plus the kit shader. The guard correctly rejected the earlier APK. Face construction also falls back to the mobile head if the optional high-detail source is missing.

The earlier eight affected player/motion/music/club suites passed for the art/menu update. The corrected face fallback and real club-to-match flow pass after the packaging change; final player art test passed again after limiting extraction to the body mesh. APK export, guard/signature and USB evidence are recorded below when complete.

Features: refined existing free player faces/hair, short-sleeve kits, stable jersey numbers, closed seams, close-camera detail LOD and small face fill. Existing scale, gait, ball, pitch and gameplay unchanged. EDIT CLUB opens the name editor. Initial 2M coins are awarded once; rename preserves spent balance. Transfers/Buy Players remains Coming Soon. The selected music loops in menus until Play, then stops before loading.

A signed AAB has now been generated at the user request for manual internal-test upload; it has not been uploaded by the agent. Source stays on the GitHub review branch. Phone visual/performance acceptance remains for the user.

Final 0.14.3 APK exported cleanly, passed required-resource guard and signature/package verification. SHA256: 00099234F5FE105E737C86DD9AE752105EE1E0EFF7E45BE7FF1851C6433BCE25 .


USB correction completed: adb install -r succeeded on authorized Infinix X6817; launch Status: ok and installed 0.14.3/code42 verified. The missing-face-loader/null-instance errors are resolved; screenshot captured while the actual game was running. Sample log reported AF_PERF fps=24 and memory_mb=181 (single sample, not sustained performance certification). One non-fatal Godot can_process/is_inside_tree scene-transition error and vendor buffer warnings remain; no script exception or fatal crash found in the sampled new process log. Existing app data retained. User visual/gameplay acceptance remains pending.


## Final Google Play testing AAB
AgenticFootball-0.14.3-play.aab, version 0.14.3/code43, package com.agenticfootball.game, target API36, 31,478,819 bytes. SHA256 E6133940725A5F43A4944C5CB2813D775D98A27425667E4E31A9BFD6A92B8756. Signature, bundletool validation, release manifest flags, required game assets and both ELF/ZIP 16 KB alignment checks passed. Delivery APK generation succeeded, including the install-time game asset pack. AAB-derived phone installation was not performed while USB was disconnected; code42 debug gameplay was verified previously. Manual Play Console upload/testing is pending. See PLAY-TESTING.md.