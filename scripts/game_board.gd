extends Node2D


const GRID_COLS: int = 12
const GRID_MAX_ROWS: int = 10
const LEVEL_PATH: String = "res://data/levels/test_level.json"

@onready var brick_grid: Node2D = $BrickGrid
@onready var ball: RigidBody2D = $Ball
@onready var slingshot: Node2D = $Slingshot
@onready var bottom_zone: Area2D = $BottomZone
@onready var flight_timer: Timer = $FlightTimer

var brick_scene: PackedScene = preload("res://scenes/Brick.tscn")
var brick_width: float = 0.0
var brick_height: float = 0.0


func _ready() -> void:
	slingshot.set_ball_reference(ball)
	_calculate_grid_dimensions()
	_load_level()
	_connect_signals()
	ball.reset_ball(slingshot.get_launch_position())
	GameManager.set_state(GameManager.GameState.AIMING)


func _calculate_grid_dimensions() -> void:
	var viewport_width: float = get_viewport_rect().size.x
	brick_width = viewport_width / GRID_COLS
	brick_height = brick_width


func _load_level() -> void:
	var level_data: Dictionary = LevelLoader.load_level(LEVEL_PATH)
	var shots: int = level_data.get("shots", 10)
	var bricks: Array = level_data.get("bricks", [])
	var breakable_count: int = 0

	var grid_origin_y: float = 100.0

	for brick_data: Dictionary in bricks:
		var brick_instance: StaticBody2D = brick_scene.instantiate()
		var col: int = brick_data["col"]
		var row: int = brick_data["row"]
		var world_x: float = col * brick_width + brick_width / 2.0
		var world_y: float = grid_origin_y + row * brick_height + brick_height / 2.0
		brick_instance.position = Vector2(world_x, world_y)
		brick_grid.add_child(brick_instance)
		brick_instance.setup(brick_data["hp"], brick_data["type"], col, row, brick_width, brick_height)

		if brick_data["type"] == "standard":
			breakable_count += 1
			brick_instance.brick_destroyed.connect(_on_brick_destroyed)

	GameManager.initialize_level(shots, breakable_count)


func _connect_signals() -> void:
	bottom_zone.body_entered.connect(_on_bottom_zone_body_entered)
	ball.exited_screen.connect(_on_ball_exited_screen)
	flight_timer.timeout.connect(_on_flight_timer_timeout)
	GameManager.state_changed.connect(_on_state_changed)
	slingshot.ball_launched.connect(_on_ball_launched)


func _on_bottom_zone_body_entered(body: Node2D) -> void:
	if body == ball:
		_end_ball_flight.call_deferred()


func _on_ball_exited_screen() -> void:
	_end_ball_flight()


func _on_flight_timer_timeout() -> void:
	_end_ball_flight()


func _end_ball_flight() -> void:
	if GameManager.current_state != GameManager.GameState.BALL_IN_FLIGHT:
		return
	flight_timer.stop()
	ball.deactivate()
	GameManager.set_state(GameManager.GameState.TURN_OVER)


func _on_state_changed(_old_state: GameManager.GameState, new_state: GameManager.GameState) -> void:
	if new_state == GameManager.GameState.AIMING:
		ball.reset_ball(slingshot.get_launch_position())


func _on_ball_launched(_direction: Vector2, _power: float) -> void:
	GameManager.consume_shot()
	GameManager.set_state(GameManager.GameState.BALL_IN_FLIGHT)
	flight_timer.start(10.0)


func _on_brick_destroyed(_brick: Node) -> void:
	GameManager.register_brick_destroyed()
	if GameManager.breakable_brick_count <= 0 and GameManager.current_state == GameManager.GameState.BALL_IN_FLIGHT:
		_end_ball_flight()
