# Approved cinematic Home v2 — 0.14.7

Implemented the approved original fictional-player stadium background with native charcoal/red controls and original line icons. Club name, colours, balance and results remain actual saved data. Existing Play, match setup, squad, edit club, coin request, modes, settings, looping music and loading handlers are preserved. Transfers remains disabled Coming Soon. Native labels support existing club names; no UI text is baked into the background.

All current builds use assets/ui/home/cinematic-home-v2.png. Celebrity portrait rendering and Photo Credits controls have been removed from Home. Archived portraits are excluded from Android exports. Policy is available from Home and Settings offline and online. Development retains Player Preview; release hides it. The artwork is not a new gameplay model or animation.

Native Home, Preview navigation, release fixture and affected economy/flow/music/quit checks pass. Source match hashes preserved. Store screenshots show the actual release layout. This new Home is in Play0.14.7/code50; phone still has the earlier0.14.6/code48 until separately rebuilt/installed.

## Historical v1 notes (superseded)

# Red Club Hub / development candidate 0.14.6 code48

Selected by the owner: concept1 (charcoal/red, large player artwork and Play).
Active project D:/football-club-2026, Godot3.6.3 GLES2. Review branch only:
codex/mobile-visual-upgrade. No production push, merge, AAB or upload.

## Home

Rebuilt the existing Home with a large Play Match target, club name/selected-kit
crest, live wallet, Settings, My Squad, Edit Club, Coin Request, Match Setup,
League/Cup/Training cards and disabled Transfers Coming Soon. All actions reuse
existing handlers. Existing resource-based loading and music-until-Play remain.
PLAYER PREVIEW is development/editor only and still opens the isolated163-bone
scene without saving or changing progress. No sign-in or purchase flow was added.

Neymar and Lamine Yamal images are unchanged Wikimedia source photographs,
rendered in clipped TextureRects in development/editor Home. In-app PHOTO CREDITS
provides author, source and license links. Full details are in
assets/ui/home/portraits-preview/CREDITS.txt. Texture imports cap at1024 pixels.
Source copyright reuse licenses are verified; athlete publicity/endorsement and
kit trademark permissions are not verified. The Google Play export excludes the
entire portrait folder. Non-development Home uses the existing original 3D hero.
The generated concept is a layout reference, not the delivered gameplay quality.

## Confirmed leave fee

Android Back, desktop Escape/window-close, or Home during an unfinished club
match opens Leave Match / Keep Playing and pauses simulation, touches and audio.
Regaining OS focus cannot resume play behind the confirmation. Cancel restores
ball mode/velocity/spin and resumes without changing coins. Confirming saves a
single fee of min(balance,1M), then returns Home. Duplicate events cannot charge
again. Failed disk writes roll back the in-memory fee and retain the match.
No charge after completed results or outside quick/league/cup contexts. The fee
is separate from match results: no invented score, league round advancement or
win reward is generated. Force-killing the app/process is not covered; the club
and economy remain device-local, not a server-enforced anti-cheat system.

## Stadium, camera and scale

Original two-tier seating with concourse, VIP fascia, rails, benches, tunnel,
roof trusses and red LED geometry. Same3264 spectator places and two baked crowd
meshes; static architecture stays material/layer batched. Roof remains hidden in
live camera views but visible during the existing entrance. No added real-time
shadow lights or third-party stadium artwork. Pitch shader, collisions and
match rules are unchanged.

Camera follows the actual possession holder smoothly, opens slightly for free
balls, and interpolates tactical/close zoom. Sideline orientation, joystick axes,
goal-mouth wing framing, intro and replay architecture remain. Uniform player
visual scale1.35 ->1.45 (+7.4%); gait model scale is synchronized and boots stay
grounded. Collision capsules, ball radius0.153m, movement speeds and original
bone hierarchy/rest poses remain unchanged. Animation is still procedural.

## Verification

Godot3.6.3/GLES2: all23 runner checks pass, including AI, controls, pass/shot,
restarts/power, three keeper suites, replay, audio, economy and real Home-match
loading/results. New match_leave_test covers native Back notification, Cancel,
focus, idempotence, low balance, disk-save failure and full-time exit. New camera
test covers actual holder targeting, smooth view changes, zoom and input axes.
Updated existing camera test waits for smooth zoom to settle; audio/intro test
fixtures are isolated from the user's saved custom kit.

Native renderer: Red Club Hub layout/navigation/profile preservation, real
Home-Preview-Home navigation, all12 preview view/motion combinations with163-bone
rest-pose checks, and stadium entrance/goal-side screenshots pass. Screenshots
are under ignored Logs/. This does not certify sustained Android performance.

USB acceptance pending: preserve the existing development package/key and saved
club using install-r. Confirm Home layout, Play/loading/music, Leave/Cancel fee,
free-ball/possession camera transitions, both goal mouths, larger players and
stadium on the owner's actual phone. No final AAB until explicitly requested.

## USB installation verified

APK Agenting-Football-0.14.6-debug.apk, 35912177 bytes.
SHA256 ba7f406f112475ad914eae36ac2bdc9c971366076cdff492766d9bf61eb9d2c0.
Godot export, signature and import/payload checks pass. Actual APK textures are
682x1024 (Neymar),767x1024 (Yamal). The resources-only Google Play PCK has127
entries and excludes both portraits and their imported texture payloads; no AAB
was generated.

adb install-r succeeded on Infinix X6817, packagecom.agenticfootball.game.dev.
Dumpsys confirms0.14.6/code48; launch Status:ok. A private pre-upgrade archive is
under ignored Saves/phone-backups, and club.json is byte-identical before the
first launch. Actual phone screenshot Logs/phone-0146-home.png shows the selected
Home and preserved club name/3M wallet. Sampled startup logs have no script error
or fatal crash; brief static Home compositor samples approach59-60FPS, which is
not match-performance certification. No match taps or coin-spending confirmations
were automated on the phone; the owner will test actual match feel.

One Windows temporary export safe-save/file-lock failure was resolved by exporting
to a fresh versioned APK filename; no antivirus/security setting was changed.
