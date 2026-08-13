class_name PlayerState
extends State

## Base for every player locomotion state. Resolves the typed actor reference once so no state
## reaches through the tree for it.

var player: Player


func setup() -> void:
	player = machine.actor as Player
	if player == null:
		Log.error("PlayerState", "%s: machine.actor is not a Player" % name)


## Transitions every grounded state shares, in priority order. Returns [code]&""[/code] when none
## apply, so a caller can fall through to its own logic.
##
## Jump outranks everything: a buffered press must survive the frame it lands on, or the buffer does
## nothing.
func grounded_transitions() -> StringName:
	if player.has_buffered_jump() and player.can_jump():
		return Player.STATE_JUMP
	if not player.is_on_floor():
		return Player.STATE_FALL
	return &""
