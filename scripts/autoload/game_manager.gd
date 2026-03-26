extends Node


enum GameState {
	AIMING,
	BALL_IN_FLIGHT,
	TURN_OVER,
	WIN,
	LOSE,
}

signal state_changed(old_state: GameState, new_state: GameState)
signal shots_updated(remaining: int, total: int)

var current_state: GameState = GameState.AIMING
var shots_remaining: int = 0
var total_shots: int = 0
var breakable_brick_count: int = 0


func initialize_level(total: int, breakable: int) -> void:
	total_shots = total
	shots_remaining = total
	breakable_brick_count = breakable
	shots_updated.emit(shots_remaining, total_shots)
	set_state(GameState.AIMING)


func set_state(new_state: GameState) -> void:
	var old_state := current_state
	current_state = new_state
	state_changed.emit(old_state, new_state)

	if new_state == GameState.TURN_OVER:
		_evaluate_turn_over()


func consume_shot() -> void:
	shots_remaining -= 1
	shots_updated.emit(shots_remaining, total_shots)


func register_brick_destroyed() -> void:
	breakable_brick_count -= 1
	if breakable_brick_count <= 0 and current_state == GameState.BALL_IN_FLIGHT:
		# Will be checked again at TURN_OVER, but can also trigger mid-flight
		pass


func _evaluate_turn_over() -> void:
	if breakable_brick_count <= 0:
		set_state(GameState.WIN)
	elif shots_remaining <= 0:
		set_state(GameState.LOSE)
	else:
		set_state(GameState.AIMING)
