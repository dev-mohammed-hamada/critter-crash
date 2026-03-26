extends GutTest


func test_level_loads_with_correct_brick_count() -> void:
	var data: Dictionary = LevelLoader.load_level("res://data/levels/test_level.json")
	var breakable_count: int = 0
	for brick: Dictionary in data["bricks"]:
		if brick["type"] == "standard":
			breakable_count += 1
	assert_eq(breakable_count, 32, "Test level should have 32 breakable bricks")
	assert_eq(data["shots"], 10, "Test level should have 10 shots")


func test_game_manager_full_win_flow() -> void:
	GameManager.initialize_level(10, 3)
	assert_eq(GameManager.current_state, GameManager.GameState.AIMING)

	GameManager.consume_shot()
	GameManager.set_state(GameManager.GameState.BALL_IN_FLIGHT)
	assert_eq(GameManager.current_state, GameManager.GameState.BALL_IN_FLIGHT)

	GameManager.register_brick_destroyed()
	GameManager.register_brick_destroyed()
	GameManager.register_brick_destroyed()
	assert_eq(GameManager.breakable_brick_count, 0)

	GameManager.set_state(GameManager.GameState.TURN_OVER)
	assert_eq(GameManager.current_state, GameManager.GameState.WIN,
		"Should reach WIN when all breakable bricks destroyed")


func test_game_manager_full_lose_flow() -> void:
	GameManager.initialize_level(2, 5)
	assert_eq(GameManager.current_state, GameManager.GameState.AIMING)

	GameManager.consume_shot()
	GameManager.set_state(GameManager.GameState.BALL_IN_FLIGHT)
	GameManager.set_state(GameManager.GameState.TURN_OVER)
	assert_eq(GameManager.current_state, GameManager.GameState.AIMING,
		"Should return to AIMING after first shot")

	GameManager.consume_shot()
	assert_eq(GameManager.shots_remaining, 0)
	GameManager.set_state(GameManager.GameState.BALL_IN_FLIGHT)
	GameManager.set_state(GameManager.GameState.TURN_OVER)
	assert_eq(GameManager.current_state, GameManager.GameState.LOSE,
		"Should reach LOSE when shots exhausted with bricks remaining")


func test_shot_counter_tracks_correctly() -> void:
	GameManager.initialize_level(5, 10)
	watch_signals(GameManager)

	GameManager.consume_shot()
	assert_eq(GameManager.shots_remaining, 4)
	assert_signal_emitted(GameManager, "shots_updated")

	GameManager.consume_shot()
	assert_eq(GameManager.shots_remaining, 3)

	GameManager.consume_shot()
	GameManager.consume_shot()
	GameManager.consume_shot()
	assert_eq(GameManager.shots_remaining, 0)


func test_win_with_only_unbreakable_bricks() -> void:
	GameManager.initialize_level(5, 0)
	assert_eq(GameManager.current_state, GameManager.GameState.AIMING)

	GameManager.consume_shot()
	GameManager.set_state(GameManager.GameState.BALL_IN_FLIGHT)
	GameManager.set_state(GameManager.GameState.TURN_OVER)
	assert_eq(GameManager.current_state, GameManager.GameState.WIN,
		"Should win immediately when 0 breakable bricks")
