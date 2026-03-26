extends GutTest


func test_load_valid_level() -> void:
	var data: Dictionary = LevelLoader.load_level("res://data/levels/test_level.json")
	assert_eq(data["shots"], 10, "Shots should be 10")
	assert_gt(data["bricks"].size(), 0, "Should have bricks")


func test_load_level_brick_count() -> void:
	var data: Dictionary = LevelLoader.load_level("res://data/levels/test_level.json")
	var bricks: Array = data["bricks"]
	assert_eq(bricks.size(), 34, "Should have 34 bricks (32 standard + 2 unbreakable)")


func test_load_level_has_unbreakable() -> void:
	var data: Dictionary = LevelLoader.load_level("res://data/levels/test_level.json")
	var bricks: Array = data["bricks"]
	var unbreakable_count: int = 0
	for brick: Dictionary in bricks:
		if brick["type"] == "unbreakable":
			unbreakable_count += 1
	assert_eq(unbreakable_count, 2, "Should have 2 unbreakable bricks")


func test_load_missing_file_returns_default() -> void:
	var data: Dictionary = LevelLoader.load_level("res://data/levels/nonexistent.json")
	assert_eq(data["shots"], 0, "Missing file should return 0 shots")
	assert_eq(data["bricks"].size(), 0, "Missing file should return empty bricks")


func test_valid_brick_fields() -> void:
	var data: Dictionary = LevelLoader.load_level("res://data/levels/test_level.json")
	var bricks: Array = data["bricks"]
	for brick: Dictionary in bricks:
		assert_true(brick.has("col"), "Brick should have col")
		assert_true(brick.has("row"), "Brick should have row")
		assert_true(brick.has("hp"), "Brick should have hp")
		assert_true(brick.has("type"), "Brick should have type")
		assert_true(brick["col"] >= 0 and brick["col"] <= 11, "Col should be 0-11")
		assert_true(brick["row"] >= 0 and brick["row"] <= 9, "Row should be 0-9")
		assert_true(brick["type"] in ["standard", "unbreakable"], "Type must be valid")
