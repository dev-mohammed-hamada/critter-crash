extends StaticBody2D


const HP_COLORS: Dictionary = {
	1: Color(0.2, 0.8, 0.2),    # Green
	2: Color(0.9, 0.85, 0.1),   # Yellow
	3: Color(0.95, 0.55, 0.1),  # Orange
	4: Color(0.9, 0.15, 0.15),  # Red
	5: Color(0.55, 0.05, 0.05), # Dark Red
	-1: Color(0.5, 0.5, 0.5),   # Gray (unbreakable)
}

signal brick_destroyed(brick: Node)
signal brick_damaged(brick: Node, remaining_hp: int)

@export var hp: int = 1
@export var type: String = "standard"
@export var grid_col: int = 0
@export var grid_row: int = 0

var is_unbreakable: bool = false

@onready var color_rect: ColorRect = $ColorRect
@onready var hp_label: Label = $HPLabel
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var particles: GPUParticles2D = $DestructionParticles


func setup(brick_hp: int, brick_type: String, col: int, row: int, width: float, height: float) -> void:
	hp = brick_hp
	type = brick_type
	grid_col = col
	grid_row = row
	is_unbreakable = (type == "unbreakable")
	var new_shape := RectangleShape2D.new()
	new_shape.size = Vector2(width - 4.0, height - 4.0)
	collision_shape.shape = new_shape

	color_rect.offset_left = -(width - 4.0) / 2.0
	color_rect.offset_top = -(height - 4.0) / 2.0
	color_rect.offset_right = (width - 4.0) / 2.0
	color_rect.offset_bottom = (height - 4.0) / 2.0

	hp_label.offset_left = -width / 2.0
	hp_label.offset_top = -height / 4.0
	hp_label.offset_right = width / 2.0
	hp_label.offset_bottom = height / 4.0

	update_visual()


func take_damage(amount: int) -> void:
	if is_unbreakable:
		return

	hp -= amount
	if hp <= 0:
		hp = 0
		brick_destroyed.emit(self)
		destroy()
	else:
		brick_damaged.emit(self, hp)
		update_visual()


func update_visual() -> void:
	var display_hp: int = hp if not is_unbreakable else -1
	var color: Color = HP_COLORS.get(display_hp, Color.WHITE)
	color_rect.color = color

	if is_unbreakable:
		hp_label.text = ""
	else:
		hp_label.text = str(hp)


func destroy() -> void:
	collision_shape.set_deferred("disabled", true)

	if particles:
		var mat := ParticleProcessMaterial.new()
		mat.direction = Vector3(0, -1, 0)
		mat.spread = 180.0
		mat.initial_velocity_min = 50.0
		mat.initial_velocity_max = 150.0
		mat.gravity = Vector3(0, 200, 0)
		mat.color = color_rect.color
		particles.process_material = mat
		particles.emitting = true

	var tween: Tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ZERO, 0.2).set_ease(Tween.EASE_IN)
	tween.tween_callback(queue_free)
