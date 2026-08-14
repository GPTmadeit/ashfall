class_name LevelRoot
extends Node3D

## Root of every playable level. The one place that hands the level's [WorldEnvironment], sun, and
## camera to [code]MoodDirector[/code], and the one place that pushes quality-tier settings onto
## lights.
##
## Levels bind on ready and unbind on exit, so the director never holds a reference to a freed
## Environment after a scene change.

## Mood applied on entry, with no blend.
@export var starting_mood: BiomeMood

## The level's environment. Its [Environment] is what MoodDirector writes to.
@export var world_environment: WorldEnvironment

## The single shadow-casting directional light.
@export var sun: DirectionalLight3D

## The camera rig, for the FOV hook.
@export var camera_rig: PlayerCamera


func _ready() -> void:
	MoodDirector.bind_world(world_environment, sun)
	if camera_rig != null:
		MoodDirector.bind_camera(_on_fov_changed)

	QualityManager.tier_changed.connect(_on_tier_changed)
	_on_tier_changed(QualityManager.tier())

	if starting_mood != null:
		MoodDirector.snap_to(starting_mood)

	tree_exiting.connect(MoodDirector.unbind_world)


## Apply the tier's shadow settings to the actual light.
##
## QualityManager writes shadow size to ProjectSettings, which does NOT reach lights that already
## exist — a gap flagged when the tier table was written. The level owns its sun, so the level is
## where the setting lands.
func _on_tier_changed(_tier: QualityManager.Tier) -> void:
	if sun == null:
		return
	sun.shadow_enabled = QualityManager.setting("shadows_enabled")
	var splits: int = QualityManager.setting("shadow_splits")
	if splits <= 1:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	else:
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 45.0


func _on_fov_changed(fov: float) -> void:
	if camera_rig != null:
		camera_rig.set_fov(fov)
