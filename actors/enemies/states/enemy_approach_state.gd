class_name EnemyApproachState
extends EnemyState

## Closing to attack range, then asking for a token.
##
## Requesting the token only once inside range keeps the queue meaningful — an enemy still walking
## across the arena has no business holding a slot.


func physics_update(delta: float) -> StringName:
	var distance := enemy.distance_to_target()
	if distance == INF:
		return Enemy.STATE_IDLE

	enemy.face_target()

	if distance <= enemy.data.attack_range:
		if enemy.request_attack_token():
			return Enemy.STATE_ATTACK
		return Enemy.STATE_REPOSITION

	var target := enemy.resolve_target()
	var goal := target.global_position.x - float(enemy.facing) * enemy.data.attack_range * 0.8
	enemy.walk_toward(goal, 0.1, delta)
	return &""
