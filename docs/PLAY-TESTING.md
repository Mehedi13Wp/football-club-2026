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
