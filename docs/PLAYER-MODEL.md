# Player model

The current visual uses assets/players/adult/athlete.glb: an adult male rigged base from Innerscene/MakeHuman under CC0. It has facial anatomy and a 163-bone skeleton. Source/license links are in THIRD-PARTY-ASSETS.md.

player_visual.gd builds team-kit/skin regions, adds a short hair cap and drives upper/lower arms and legs for idle/run/kick states. Rotations are converted from world axes into each bone's rest basis. Collision/movement remain separate in footballer.gd.

This replaces the previous small stylized rig, but it is still a base-mesh treatment. Production uniforms, textured variations and captured football animations remain work, as listed in ART-DIRECTION.md. Desktop software skinning is used for the old Intel HD driver; mobile hardware skinning must be validated on the phone.


0.14.2 refines the existing athlete using shared processed mobile body meshes, a close-camera head extracted from the original high-detail CC0 mesh, scalp-following hair, rest-coordinate kit shading and a font-derived number atlas. See PLAYER-DETAIL.md for LOD, validation and limits. No new paid character model added.
