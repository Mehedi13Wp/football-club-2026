# Red Home, loading and coin economy — 0.14.0

The approved Home design uses a charcoal background, red accents, a primary PLAY MATCH button, bordered navigation, a live 3D club-kit preview and League/Cup/Training cards. MY SQUAD displays the existing starting XI. TRANSFERS shows COMING SOON with a disabled BUY PLAYERS button, reserved for future listings; no purchase transactions or coin deductions are available.

PLAY MATCH uses the saved quick-match opponent. MATCH SETUP changes opponent and difficulty separately. The actual interactive resource loader drives a monotonic progress bar from 0% to 100%; the displayed percentage never leads completed resource stages. The menu holds 100% briefly before opening the loaded match. Resource failures show a retry route to Home.

## Coins

- New club/profile: 2,000,000 coins once. Existing club saves migrate once without losing their progress. Renaming does not award another grant.
- Match win: +1,000,000. Match loss: -1,000,000, floored at zero. Draw: no change.
- Tied cup matches settle only after the penalty shootout. Repeated result callbacks cannot credit/debit twice.
- COIN REQUEST grants 2,000,000 only when the current balance is below 2,000,000.
- At most three successful requests in any rolling 24-hour interval, subject to the balance check on each request. No purchase or advertisement is required.
- Balance and claim timestamps are saved locally with club progress. Reload preserves the claim limit. Claim-save failure rolls the in-memory grant back.

This is an offline, device-local economy, not an authenticated server wallet. Local clock rollback is bounded by the last accepted claim time; device clock changes, save editing, reinstall or clearing app data cannot be securely prevented without a server. There is no real-money buying, selling or withdrawal.

## Verification

club_flow_test covers club creation, navigation, transfers/squad pages, eligible/blocked coin requests and existing league/cup progression. coin_economy_test checks migration, rewards/loss floor, idempotency, cup settlement, threshold, rolling claim expiry, save reload and clock rollback. club_match_test opens the real match through the loading flow, checks club context and saves a completed match once. Its deadline uses elapsed time to accommodate visible loading animation even when rendering is disabled.

Native screenshots of Home and loading were visually inspected. red_loading_preview verifies monotonic progress bounded by actual resource completion and a ready PackedScene at 100%. Screenshots and preview save files stay in ignored Logs/.

0.14.1 bundles the user-selected Energetic Electro Tune by TinyWorlds under CC0. The first 12 seconds play once per Home instance with fades, Sound/Skip controls and focus pause; music stops before gameplay. See assets/audio/music/README.md and THIRD-PARTY-ASSETS.md.


0.14.2: EDIT CLUB opens the existing name editor. The welcome 2M remains a single grant; a rename test now uses a spent 1.2M balance and requires it to remain unchanged. Menu music now loops until Play, which stops it before loading.
