extends Node

## Owns the bus layout, the pooled positional SFX players, music stem mixing, and ducking rules.
##
## Reads its music-stem mask and reverb-wet target from the active [code]BiomeMood[/code] so that
## audio and visuals change on the same transition curve rather than drifting apart.
##
## Populated in Phase 8. [code]MoodDirector[/code] will call into it from Phase 4 behind a
## no-op-safe interface.
