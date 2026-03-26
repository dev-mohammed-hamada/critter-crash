class_name LevelLoader
extends RefCounted


const VALID_TYPES: Array[String] = ["standard", "unbreakable"]


static func load_level(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		push_warning("LevelLoader: File not found: %s" % path)
		return {"shots": 0, "bricks": []}

	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_warning("LevelLoader: Cannot open file: %s" % path)
		return {"shots": 0, "bricks": []}

	var json_text := file.get_as_text()
	file.close()

	var json := JSON.new()
	var error := json.parse(json_text)
	if error != OK:
		push_warning("LevelLoader: JSON parse error in %s: %s" % [path, json.get_error_message()])
		return {"shots": 0, "bricks": []}

	var data: Variant = json.data
	if not data is Dictionary:
		push_warning("LevelLoader: Root is not a Dictionary in %s" % path)
		return {"shots": 0, "bricks": []}

	var level_data: Dictionary = data as Dictionary
	var shots: int = level_data.get("shots", 0)
	if shots <= 0:
		push_warning("LevelLoader: Invalid shots count in %s" % path)
		shots = 1

	var raw_bricks: Array = level_data.get("bricks", [])
	var valid_bricks: Array[Dictionary] = []

	for i in range(raw_bricks.size()):
		var brick: Variant = raw_bricks[i]
		if not brick is Dictionary:
			push_warning("LevelLoader: Brick %d is not a Dictionary, skipping" % i)
			continue

		var b: Dictionary = brick as Dictionary
		var col: int = b.get("col", -1)
		var row: int = b.get("row", -1)
		var hp: int = b.get("hp", 0)
		var type: String = b.get("type", "")

		if col < 0 or col > 11:
			push_warning("LevelLoader: Brick %d has invalid col %d, skipping" % [i, col])
			continue
		if row < 0 or row > 9:
			push_warning("LevelLoader: Brick %d has invalid row %d, skipping" % [i, row])
			continue
		if type not in VALID_TYPES:
			push_warning("LevelLoader: Brick %d has invalid type '%s', skipping" % [i, type])
			continue
		if type == "standard" and (hp < 1 or hp > 5):
			push_warning("LevelLoader: Brick %d has invalid hp %d, skipping" % [i, hp])
			continue
		if type == "unbreakable":
			hp = -1

		valid_bricks.append({"col": col, "row": row, "hp": hp, "type": type})

	return {"shots": shots, "bricks": valid_bricks}
