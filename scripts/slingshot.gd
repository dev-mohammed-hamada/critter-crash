extends Node2D


const MIN_POWER: float = 300.0
const MAX_POWER: float = 900.0
const FIXED_TAP_POWER: float = 600.0
const MAX_DRAG_DISTANCE: float = 200.0
const TRAJECTORY_SEGMENT_LENGTH: float = 800.0
const MAX_BOUNCES: int = 3

signal ball_launched(direction: Vector2, power: float)

@onready var trajectory_line: Line2D = $TrajectoryLine
@onready var aim_ray: RayCast2D = $AimRayCast

var ball: RigidBody2D = null
var is_dragging: bool = false
var drag_start: Vector2 = Vector2.ZERO
var aim_direction: Vector2 = Vector2.UP
var aim_power: float = 0.0


func _ready() -> void:
	trajectory_line.clear_points()


func set_ball_reference(ball_node: RigidBody2D) -> void:
	ball = ball_node


func get_launch_position() -> Vector2:
	return global_position


func _unhandled_input(event: InputEvent) -> void:
	if GameManager.current_state != GameManager.GameState.AIMING:
		return

	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed:
			if touch.position.y < global_position.y - 50.0:
				_handle_tap(touch.position)
			else:
				is_dragging = true
				drag_start = touch.position
		else:
			if is_dragging:
				_release_drag()

	elif event is InputEventScreenDrag:
		if is_dragging:
			_handle_drag(event as InputEventScreenDrag)

	elif event is InputEventMouseButton:
		var mouse: InputEventMouseButton = event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT:
			if mouse.pressed:
				if mouse.position.y < global_position.y - 50.0:
					_handle_tap(mouse.position)
				else:
					is_dragging = true
					drag_start = mouse.position
			else:
				if is_dragging:
					_release_drag()

	elif event is InputEventMouseMotion and is_dragging:
		var motion: InputEventMouseMotion = event as InputEventMouseMotion
		_handle_drag_position(motion.position)


func _handle_tap(tap_position: Vector2) -> void:
	if ball == null:
		return
	var direction: Vector2 = (tap_position - global_position).normalized()
	if direction.y >= 0:
		return
	ball.global_position = global_position
	ball.launch(direction, FIXED_TAP_POWER)
	ball_launched.emit(direction, FIXED_TAP_POWER)
	trajectory_line.clear_points()


func _handle_drag(drag_event: InputEventScreenDrag) -> void:
	_handle_drag_position(drag_event.position)


func _handle_drag_position(current_pos: Vector2) -> void:
	var drag_vector: Vector2 = drag_start - current_pos
	var drag_distance: float = drag_vector.length()
	if drag_distance < 10.0:
		trajectory_line.clear_points()
		return

	aim_direction = drag_vector.normalized()
	if aim_direction.y >= 0:
		aim_direction.y = -0.1
		aim_direction = aim_direction.normalized()

	var power_ratio: float = clampf(drag_distance / MAX_DRAG_DISTANCE, 0.0, 1.0)
	aim_power = lerpf(MIN_POWER, MAX_POWER, power_ratio)
	_update_trajectory()


func _release_drag() -> void:
	is_dragging = false
	if ball == null or aim_power < MIN_POWER:
		trajectory_line.clear_points()
		return

	ball.global_position = global_position
	ball.launch(aim_direction, aim_power)
	ball_launched.emit(aim_direction, aim_power)
	trajectory_line.clear_points()
	aim_power = 0.0


func _update_trajectory() -> void:
	trajectory_line.clear_points()

	var space_state: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var current_pos: Vector2 = global_position
	var current_dir: Vector2 = aim_direction
	var points: PackedVector2Array = PackedVector2Array()
	points.append(to_local(current_pos))

	for bounce_idx in range(MAX_BOUNCES + 1):
		var query := PhysicsRayQueryParameters2D.create(
			current_pos + current_dir * 2.0,
			current_pos + current_dir * TRAJECTORY_SEGMENT_LENGTH,
			5
		)
		if ball:
			query.exclude = [ball.get_rid()]

		var result: Dictionary = space_state.intersect_ray(query)
		if result.is_empty():
			points.append(to_local(current_pos + current_dir * TRAJECTORY_SEGMENT_LENGTH))
			break
		else:
			var hit_pos: Vector2 = result["position"]
			var hit_normal: Vector2 = result["normal"]
			points.append(to_local(hit_pos))
			current_pos = hit_pos
			current_dir = current_dir.bounce(hit_normal)

	trajectory_line.points = points
