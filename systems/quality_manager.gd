extends Node

## Owns the Low/Mid/High tier definitions, first-launch auto-detection, the user override, and
## dynamic resolution.
##
## Applies: render scale, MSAA, shadow size and split count, fog-card density, glow levels,
## screen-texture FX gating, and [code]Engine.max_fps[/code].
##
## Dynamic resolution rule (Phase 4): if the 30-frame rolling average frame time exceeds the tier
## budget for 2 s, drop [code]scaling_3d/scale[/code] by 0.05 with a floor of 0.6, and recover
## slowly. Never adjust during a boss attack telegraph — bosses raise a hold flag.
##
## Populated in Phase 4. Phase 1 uses it only to set [code]Engine.max_fps[/code].
