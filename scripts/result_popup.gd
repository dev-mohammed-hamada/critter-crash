extends CanvasLayer


@onready var panel: PanelContainer = $CenterContainer/PanelContainer
@onready var title_label: Label = $CenterContainer/PanelContainer/VBoxContainer/TitleLabel
@onready var retry_button: Button = $CenterContainer/PanelContainer/VBoxContainer/RetryButton
@onready var next_level_button: Button = $CenterContainer/PanelContainer/VBoxContainer/NextLevelButton


func _ready() -> void:
	visible = false
	GameManager.state_changed.connect(_on_state_changed)
	retry_button.pressed.connect(_on_retry_pressed)
	next_level_button.pressed.connect(_on_next_level_pressed)


func _on_state_changed(_old_state: GameManager.GameState, new_state: GameManager.GameState) -> void:
	if new_state == GameManager.GameState.WIN:
		title_label.text = "Victory!"
		retry_button.visible = true
		next_level_button.visible = true
		visible = true
	elif new_state == GameManager.GameState.LOSE:
		title_label.text = "Out of Shots!"
		retry_button.visible = true
		next_level_button.visible = false
		visible = true
	else:
		visible = false


func _on_retry_pressed() -> void:
	get_tree().reload_current_scene()


func _on_next_level_pressed() -> void:
	get_tree().reload_current_scene()
