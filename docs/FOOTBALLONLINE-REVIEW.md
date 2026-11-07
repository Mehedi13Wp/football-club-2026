# FootballOnline supplied-source review — 2026-10-21

Upstream matched by README and source layout: https://github.com/Collywobbles007/FootballOnline .

Input: D:/DOWNLOADS/FootballOnline-main.zip (226877320 bytes, 736 entries, approximately 336 MiB expanded). Inspected in place; selected FBX files imported into isolated D:/FootballOnline-Review. Nothing was executed from the supplied archive.

## Findings
Unity project settings name 2021.3.14f1; README says last tested with 2021.3.19f1. 56 C# files, 34 Unity AnimationClip files, 14 FBX models/animation sources. Photon Fusion and KCC must be obtained separately; no Packages manifest is supplied. This is third-person multiplayer futsal, not an Android 11v11 AI team game.

ThirdPersonPlayer.cs contains directional kicking, power bars, preloaded actions and range-based tackling. ServerBall.cs handles possession, release, target passing and projectile shooting. KeeperController.cs distinguishes incoming shot side/height and schedules catches/dives. These are useful design references; no C# source was copied into the Godot implementation.

Godot 3 successfully loaded the imported Footballer24.fbx and Goalkeeper_Animations.fbx scenes. Footballer: 104 bones and nine clips (RunFwd, KickFwd, RunPass, StandingPass, etc.). Keeper: 91 bones and nine clips (Dive Left/Right, Catch Midriff, Roll Pass, etc.). Unity .anim clips store humanoid float/muscle curves rather than directly reusable Godot transform tracks.

## Asset status
The root license is GPLv3. No separate asset provenance/license document was found. Skeleton names and an animation take mention Mixamo; this does not establish the provenance of every clip. Raw third-party animation redistribution terms need clarification before publishing these assets to our source repository. Adobe reference: https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html . Supplied FBX, audio and Unity animation data remain in local review only and are not bundled in the game or uploaded to GitHub.

## Implemented original Godot work
- Lead pass targeting uses the intended receiver's movement and estimated travel time; retains bounded speed and receiving-player pursuit.
- Goal-targeted shot velocity accounts for travel time and gravity, with stick aim or keeper-side aim.
- Close foot touches vary slightly with locomotion without losing stable arcade possession.
- Both keepers predict incoming free-ball trajectories, reposition within the goalmouth, catch reachable moderate shots or parry fast shots. Catches have a brief hold followed by a teammate pass or clearance. No remote catch/teleport.
- Save reach pose is original procedural animation. Existing CC0 Quaternius locomotion now runs in the match as well as Player Lab; clip data is shared and only required ancestor/bone chains are evaluated.

This is an incremental implementation, not a port of the Unity game or a claim of professional visual parity. Detailed authored football animations from this archive remain pending provenance and retargeting validation. Online Photon functionality and scenery were not integrated.
