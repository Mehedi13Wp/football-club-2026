# Pitch graphics: 0.13.2

Removed unfiltered 90-cells-per-metre procedural grass grain that produced visible pixel flicker under camera movement. Grass now uses smooth interpolated variation, softer mowing stripes, distance-faded fine detail and no specular highlights. No large texture, extra grass mesh or renderer migration was added.

Pitch paint is now drawn once inside the shared grass shader with a perspective-distance pixel-footprint estimate and soft edge coverage. This avoids relying on GLES3 shader derivatives. Old ground-paint geometry is hidden in Match and removed in Training; goal posts/net and field physics are retained. The shader includes boundaries, halfway/centre circle, penalty/six-yard boxes, penalty arcs/spots and corner arcs.

Native GLES2 test: under the same 0.008 m camera move, mean RGB change fell from 0.041455 with the old shader to 0.000221 with the new shader (about 99.5% lower in the controlled patch test). This measures that rendered sample, not whole-game phone performance or a promise of zero aliasing. Actual Match preview: Logs/pitch-smooth-preview.png. Shader/payload regressions for broadcast/input, presentation and Training passed. No shader compile errors were logged.

0.13.2 / code30 USB APK includes the approved natural corner update and the smoother pitch. Player/ball sizes remain at their production values; the previously proposed increases are still preview-only. Final phone appearance/performance requires USB testing. No new AAB generated: final AAB remains deferred until explicitly requested.

Reference for GLES2 shader limitations: https://docs.godotengine.org/en/3.6/tutorials/rendering/gles2_gles3_differences.html

## Lighting adjustment 0.13.3
Increased the grass palette and ambient fill after feedback that the smooth pitch looked too dark. Native rendering and the existing controlled shimmer check passed (new sampled change 0.000210). Match and Training both use brighter lighting. No additional lights or shadow passes were introduced. Phone brightness/performance acceptance remains pending.
