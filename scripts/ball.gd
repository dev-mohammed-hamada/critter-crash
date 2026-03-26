extends RigidBody2D


const MAX_SPEED: float = 1200.0
const SCREEN_BOTTOM_MARGIN: float = 50.0

signal brick_hit(brick: Node)
signal exited_screen()

var is_active: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	freeze = true
	visible = false
	queue_redraw()


func _draw() -> void:
	if is_active:
		draw_circle(Vector2.ZERO, 15.0, Color.WHITE)


func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	if not is_active:
		return
	state.linear_velocity = state.linear_velocity.limit_length(MAX_SPEED)


func _physics_process(_delta: float) -> void:
	if not is_active:
		return
	var viewport_height: float = get_viewport_rect().size.y
	if global_position.y > viewport_height + SCREEN_BOTTOM_MARGIN:
		deactivate()
		exited_screen.emit()


func launch(direction: Vector2, power: float) -> void:
	is_active = true
	freeze = false
	visible = true
	linear_velocity = direction.normalized() * power
	queue_redraw()


func reset_ball(pos: Vector2) -> void:
	is_active = false
	freeze = true
	visible = false
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	global_position = pos


func deactivate() -> void:
	is_active = false
	freeze = true
	visible = false
	linear_velocity = Vector2.ZERO
	angular_velocity = 0.0
	queue_redraw()


func _on_body_entered(body: Node) -> void:
	if not is_active:
		return
	if body.has_method("take_damage"):
		body.take_damage(1)
		brick_hit.emit(body)
