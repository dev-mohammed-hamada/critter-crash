extends GutTest


var ball_scene: PackedScene = preload("res://scenes/Ball.tscn")
var ball: RigidBody2D


func before_each() -> void:
	ball = ball_scene.instantiate()
	add_child(ball)


func after_each() -> void:
	ball.queue_free()


func test_initial_state_is_inactive() -> void:
	assert_false(ball.is_active, "Ball should start inactive")


func test_launch_sets_active() -> void:
	ball.launch(Vector2.UP, 500.0)
	assert_true(ball.is_active, "Ball should be active after launch")


func test_launch_sets_velocity() -> void:
	ball.launch(Vector2.UP, 500.0)
	assert_almost_eq(ball.linear_velocity.length(), 500.0, 1.0,
		"Ball velocity magnitude should match launch power")


func test_reset_deactivates_ball() -> void:
	ball.launch(Vector2.UP, 500.0)
	ball.reset_ball(Vector2(540, 1750))
	assert_false(ball.is_active, "Ball should be inactive after reset")
	assert_eq(ball.linear_velocity, Vector2.ZERO, "Velocity should be zero after reset")


func test_deactivate_stops_ball() -> void:
	ball.launch(Vector2.UP, 500.0)
	ball.deactivate()
	assert_false(ball.is_active, "Ball should be inactive after deactivate")
	assert_false(ball.visible, "Ball should be hidden after deactivate")


func test_max_speed_constant() -> void:
	assert_eq(ball.MAX_SPEED, 1200.0, "MAX_SPEED should be 1200.0")


func test_exited_screen_signal_exists() -> void:
	assert_has_signal(ball, "exited_screen")


func test_brick_hit_signal_exists() -> void:
	assert_has_signal(ball, "brick_hit")
