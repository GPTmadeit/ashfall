extends Node

## The single entry point for atmosphere. Holds one active [BiomeMood] and lerps every parameter in
## it together over one duration.
##
## Levels drive it with [Area3D] triggers calling [method transition_to]. **Nothing else in the
## project may poke [WorldEnvironment], the sun, or the grade shader directly** — that rule is the
## entire reason the eerie shift reads as intentional instead of as stacked effects.
##
## Degrades gracefully: with no environment or sun registered it still tracks state and still drives
## the global shader uniforms, so a scene opened on its own with F6 renders rather than erroring.

## Emitted every frame of a transition, with the blended mood and progress 0–1.
signal mood_changed(mood: BiomeMood, progress: float)

## Emitted once a transition completes.
signal transition_finished(mood: BiomeMood)

## Global shader uniform every character shader reads for its rim light.
const RIM_UNIFORM: StringName = &"ashfall_rim_color"

## Global shader uniform the foliage shader reads.
const WIND_UNIFORM: StringName = &"ashfall_wind_strength"

## The mood currently applied. Never null after [method _ready].
var current: BiomeMood

var _from: BiomeMood
var _to: BiomeMood
var _elapsed: float = 0.0
var _duration: float = 0.0
var _environment: Environment
var _sun: DirectionalLight3D
var _camera_hook: Callable


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	current = BiomeMood.new()
	_register_globals()
	_apply(current)


func _process(delta: float) -> void:
	if _to == null:
		return

	_elapsed += delta
	var t := 1.0 if _duration <= 0.0 else clampf(_elapsed / _duration, 0.0, 1.0)
	current = BiomeMood.blend(_from, _to, t)
	_apply(current)
	mood_changed.emit(current, t)

	if t >= 1.0:
		var finished := _to
		_from = null
		_to = null
		set_process(false)
		transition_finished.emit(finished)


## Blend to [param mood] over [param duration] seconds. Zero duration snaps.
##
## Interrupting a transition blends from wherever it currently *is*, not from where it started —
## walking back out of a trigger volume halfway must not pop.
func transition_to(mood: BiomeMood, duration: float = 2.0) -> void:
	if mood == null:
		Log.warn("MoodDirector", "transition_to(null) ignored")
		return

	_from = current
	_to = mood
	_elapsed = 0.0
	_duration = maxf(0.0, duration)

	if _duration <= 0.0:
		current = mood
		_apply(current)
		transition_finished.emit(mood)
		_to = null
		return
	set_process(true)


## Snap to [param mood] with no blend. Scene entry and respawns, where easing in from the previous
## area's look would read as a bug.
func snap_to(mood: BiomeMood) -> void:
	transition_to(mood, 0.0)


## Register the level's [WorldEnvironment] and sun. Levels call this on ready.
func bind_world(environment: WorldEnvironment, sun: DirectionalLight3D) -> void:
	_environment = environment.environment if environment != null else null
	_sun = sun
	_apply(current)


## Register a callback receiving the blended camera FOV, so the rig stays the only thing that
## touches its own [Camera3D].
func bind_camera(hook: Callable) -> void:
	_camera_hook = hook
	if current != null and _camera_hook.is_valid():
		_camera_hook.call(current.camera_fov)


## Release level-owned references. Called on scene teardown so a freed Environment is never touched.
func unbind_world() -> void:
	_environment = null
	_sun = null
	_camera_hook = Callable()


## True while a blend is running.
func is_transitioning() -> bool:
	return _to != null


func _apply(mood: BiomeMood) -> void:
	if mood == null:
		return

	# Global shader parameters reach every material at once without a per-material loop, which is
	# what keeps a whole biome's worth of foliage and characters on one write per frame.
	RenderingServer.global_shader_parameter_set(RIM_UNIFORM, mood.rim_color)
	RenderingServer.global_shader_parameter_set(WIND_UNIFORM, mood.wind_strength)

	if _environment != null:
		_environment.fog_enabled = true
		_environment.fog_light_color = mood.fog_color
		_environment.fog_density = mood.fog_density
		_environment.fog_height = mood.fog_height_max
		_environment.fog_height_density = mood.fog_density
		_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		_environment.ambient_light_color = mood.ambient_color
		_environment.ambient_light_energy = mood.ambient_energy

	if _sun != null:
		_sun.light_color = mood.sun_color
		_sun.light_energy = mood.sun_energy
		_sun.rotation = mood.sun_euler()

	if _camera_hook.is_valid():
		_camera_hook.call(mood.camera_fov)


## Global shader parameters must exist before any shader reads them, or every material that
## references one fails to compile. Declaring them here rather than in project.godot keeps the
## default in the same file as the code that writes it.
func _register_globals() -> void:
	if RenderingServer.global_shader_parameter_get(RIM_UNIFORM) == null:
		RenderingServer.global_shader_parameter_add(
			RIM_UNIFORM, RenderingServer.GLOBAL_VAR_TYPE_COLOR, Color(1.0, 0.85, 0.6)
		)
	if RenderingServer.global_shader_parameter_get(WIND_UNIFORM) == null:
		RenderingServer.global_shader_parameter_add(
			WIND_UNIFORM, RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.35
		)
