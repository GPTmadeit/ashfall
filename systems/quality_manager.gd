extends Node

## Owns the Low/Mid/High tier definitions and applies them.
##
## Phase 1 implements only the frame-rate cap — enough for the debug overlay to report a tier and
## for the device to be held to its target. Render scale, MSAA, shadow settings, fog-card density,
## glow, screen-texture gating, first-launch benchmarking, and dynamic resolution all arrive in
## Phase 4 ([code]docs/TECH.md §5[/code]). Do not extend this file before then.

## Emitted after a tier change has been applied.
signal tier_changed(tier: Tier)

enum Tier { LOW, MID, HIGH }

## Frame-rate target per tier. The rest of the tier table lands in Phase 4.
const TARGET_FPS: Dictionary[Tier, int] = {
	Tier.LOW: 30,
	Tier.MID: 60,
	Tier.HIGH: 60,
}

var _tier: Tier = Tier.MID


func _ready() -> void:
	apply(_tier)


## Switch to [param to] and apply everything it governs.
func apply(to: Tier) -> void:
	_tier = to
	Engine.max_fps = TARGET_FPS[to]
	Log.info("QualityManager", "tier %s, max_fps %d" % [tier_name(), Engine.max_fps])
	tier_changed.emit(_tier)


## The active tier.
func tier() -> Tier:
	return _tier


## Active tier as a display string, for the debug overlay and the settings menu.
func tier_name() -> String:
	return Tier.find_key(_tier) as String


## Frame budget for the active tier, milliseconds. 16.6 at 60 FPS, 33.3 at 30.
func frame_budget_ms() -> float:
	return 1000.0 / float(TARGET_FPS[_tier])
