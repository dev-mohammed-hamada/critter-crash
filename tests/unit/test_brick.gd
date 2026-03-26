extends GutTest


var brick_scene: PackedScene = preload("res://scenes/Brick.tscn")
var brick: StaticBody2D


func before_each() -> void:
	brick = brick_scene.instantiate()
	add_child(brick)


func after_each() -> void:
	if is_instance_valid(brick):
		brick.queue_free()


func test_setup_standard_brick() -> void:
	brick.setup(3, "standard", 2, 1, 90.0, 90.0)
	assert_eq(brick.hp, 3, "HP should be 3")
	assert_eq(brick.type, "standard", "Type should be standard")
	assert_eq(brick.grid_col, 2, "Column should be 2")
	assert_eq(brick.grid_row, 1, "Row should be 1")
	assert_false(brick.is_unbreakable, "Standard brick should not be unbreakable")


func test_setup_unbreakable_brick() -> void:
	brick.setup(-1, "unbreakable", 5, 3, 90.0, 90.0)
	assert_true(brick.is_unbreakable, "Unbreakable brick should be unbreakable")
	assert_eq(brick.hp, -1, "HP should be -1 for unbreakable")


func test_take_damage_reduces_hp() -> void:
	brick.setup(3, "standard", 0, 0, 90.0, 90.0)
	brick.take_damage(1)
	assert_eq(brick.hp, 2, "HP should decrease by 1")


func test_take_damage_emits_damaged_signal() -> void:
	brick.setup(3, "standard", 0, 0, 90.0, 90.0)
	watch_signals(brick)
	brick.take_damage(1)
	assert_signal_emitted(brick, "brick_damaged")


func test_take_damage_at_zero_hp_emits_destroyed() -> void:
	brick.setup(1, "standard", 0, 0, 90.0, 90.0)
	watch_signals(brick)
	brick.take_damage(1)
	assert_signal_emitted(brick, "brick_destroyed")


func test_unbreakable_ignores_damage() -> void:
	brick.setup(-1, "unbreakable", 0, 0, 90.0, 90.0)
	brick.take_damage(1)
	assert_eq(brick.hp, -1, "Unbreakable brick HP should not change")


func test_unbreakable_no_destroyed_signal() -> void:
	brick.setup(-1, "unbreakable", 0, 0, 90.0, 90.0)
	watch_signals(brick)
	brick.take_damage(1)
	assert_signal_not_emitted(brick, "brick_destroyed")


func test_update_visual_hp3_orange() -> void:
	brick.setup(3, "standard", 0, 0, 90.0, 90.0)
	var color_rect: ColorRect = brick.get_node("ColorRect")
	var expected_color := Color(0.95, 0.55, 0.1)
	assert_almost_eq(color_rect.color.r, expected_color.r, 0.01, "Red channel should match orange")
	assert_almost_eq(color_rect.color.g, expected_color.g, 0.01, "Green channel should match orange")


func test_update_visual_hp1_green() -> void:
	brick.setup(1, "standard", 0, 0, 90.0, 90.0)
	var color_rect: ColorRect = brick.get_node("ColorRect")
	var expected_color := Color(0.2, 0.8, 0.2)
	assert_almost_eq(color_rect.color.g, expected_color.g, 0.01, "Green channel should match green")


func test_hp_label_shows_number() -> void:
	brick.setup(2, "standard", 0, 0, 90.0, 90.0)
	var label: Label = brick.get_node("HPLabel")
	assert_eq(label.text, "2", "Label should show HP number")


func test_unbreakable_label_empty() -> void:
	brick.setup(-1, "unbreakable", 0, 0, 90.0, 90.0)
	var label: Label = brick.get_node("HPLabel")
	assert_eq(label.text, "", "Unbreakable brick label should be empty")


func test_brick_destroyed_signal_exists() -> void:
	assert_has_signal(brick, "brick_destroyed")


func test_brick_damaged_signal_exists() -> void:
	assert_has_signal(brick, "brick_damaged")
