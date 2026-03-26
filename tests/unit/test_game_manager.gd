extends GutTest


func before_each() -> void:
	GameManager.initialize_level(10, 5)


func test_initialize_level_sets_shots() -> void:
	assert_eq(GameManager.shots_remaining, 10, "Should have 10 shots remaining")
	assert_eq(GameManager.total_shots, 10, "Total shots should be 10")


func test_initialize_level_sets_brick_count() -> void:
	assert_eq(GameManager.breakable_brick_count, 5, "Should have 5 breakable bricks")


func test_initialize_level_sets_aiming_state() -> void:
	assert_eq(GameManager.current_state, GameManager.GameState.AIMING,
		"Should start in AIMING state")


func test_consume_shot_decrements() -> void:
	GameManager.consume_shot()
	assert_eq(GameManager.shots_remaining, 9, "Shots should decrement to 9")


func test_consume_shot_emits_signal() -> void:
	watch_signals(GameManager)
	GameManager.consume_shot()
	assert_signal_emitted(GameManager, "shots_updated")


func test_set_state_emits_signal() -> void:
	watch_signals(GameManager)
	GameManager.set_state(GameManager.GameState.BALL_IN_FLIGHT)
	assert_signal_emitted(GameManager, "state_changed")


func test_turn_over_transitions_to_aiming_when_shots_remain() -> void:
	GameManager.consume_shot()
	GameManager.set_state(GameManager.GameState.TURN_OVER)
	assert_eq(GameManager.current_state, GameManager.GameState.AIMING,
		"Should transition to AIMING when shots and bricks remain")


func test_turn_over_transitions_to_win_when_no_bricks() -> void:
	GameManager.breakable_brick_count = 0
	GameManager.set_state(GameManager.GameState.TURN_OVER)
	assert_eq(GameManager.current_state, GameManager.GameState.WIN,
		"Should transition to WIN when no breakable bricks")


func test_turn_over_transitions_to_lose_when_no_shots() -> void:
	GameManager.shots_remaining = 0
	GameManager.set_state(GameManager.GameState.TURN_OVER)
	assert_eq(GameManager.current_state, GameManager.GameState.LOSE,
		"Should transition to LOSE when no shots and bricks remain")


func test_register_brick_destroyed_decrements() -> void:
	GameManager.register_brick_destroyed()
	assert_eq(GameManager.breakable_brick_count, 4,
		"Breakable brick count should decrement to 4")


func test_state_changed_signal_exists() -> void:
	assert_has_signal(GameManager, "state_changed")


func test_shots_updated_signal_exists() -> void:
	assert_has_signal(GameManager, "shots_updated")
