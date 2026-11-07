# Selected pregame music — Energetic Electro Tune

Energetic Electro Tune by TinyWorlds, selected by the owner from three 12-second previews.
Source: https://opengameart.org/content/energetic-electro-tune
Original: https://opengameart.org/sites/default/files/mixdown.ogg
License: CC0 1.0 Universal — https://creativecommons.org/publicdomain/zero/1.0/
Selection and source verification: 2026-10-23.

prematch.ogg contains the first 12 seconds, loudness-normalized to -16 LUFS / -1.5 dB true-peak target and re-encoded as stereo 44.1 kHz OGG Vorbis. The excerpt loops in the menu until Play; import metadata and runtime both enable looping. Original SHA256 is recorded in Logs/music-previews/source-checksums.json. Derivative SHA256: 104854B2C833F263A340505C4A3178DC141C0197F9F88AB742B9FB49CA14A6B7.

The Home controller fades in over 0.4 seconds at reduced mix level, then loops until the user launches a match/training. It follows SOUND, pauses on focus loss and offers SKIP MUSIC. Play stops music before loading, and scene exit also stops it. Returning from a match creates a fresh Home instance and resumes menu music.