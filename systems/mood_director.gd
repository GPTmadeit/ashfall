extends Node

## The single entry point for atmosphere. Holds one active [code]BiomeMood[/code] Resource and
## lerps every parameter in it — fog, ambient energy, sun, LUT blend, vignette, grain, chromatic
## aberration, wind, camera FOV, reverb wet, music stem mask, particle preset — together over one
## duration.
##
## Levels drive it with [code]Area3D[/code] triggers calling
## [code]MoodDirector.transition_to(mood, duration)[/code]. Nothing else in the project is allowed
## to poke [WorldEnvironment], the sun, or the grade shader directly. That rule is the whole reason
## the eerie shift reads as intentional instead of as stacked effects.
##
## Populated in Phase 4.
