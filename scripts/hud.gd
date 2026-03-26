extends CanvasLayer


@onready var shot_label: Label = $ShotLabel
@onready var restart_button: Button = $RestartButton


func _ready() -> void:
	GameManager.shots_updated.connect(_on_shots_updated)
	restart_button.pressed.connect(_on_restart_pressed)


func _on_shots_updated(remaining: int, total: int) -> void:
	shot_label.text = "Shots: %d/%d" % [remaining, total]


func _on_restart_pressed() -> void:
	get_tree().reload_current_scene()
