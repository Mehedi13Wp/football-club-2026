# Free animation review candidate

Source: https://quaternius.com/packs/universalanimationlibrary.html (CC0; Standard free pack). Existing licensed locomotion.json is reused; no paid pack or FootballOnline assets were introduced. Source pack license is retained in assets/animations/quaternius/LICENSE.txt.

Candidate adapter is tests/authored_motion_candidate.gd. Reproduce with tests/animation_candidate_video.gd; it captures 59 frames at fixed 0.1-second animation steps to Logs/candidate-frames. Encode at 10 fps. This is a pose/motion review, not a realtime FPS benchmark or gameplay performance recording.

Preview has idle, jog and sprint using authored lower-body rotation deltas, with the existing procedural upper-body motion. Current shortcomings: foot grounding, stride-to-distance matching and upper/lower-body phase fit need further refinement before production. Player mesh, kit, boots and production gait have not been replaced. User approval is required before applying the candidate across the team, as agreed in conversation.
