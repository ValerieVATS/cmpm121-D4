extends "res://tests/test_case.gd"


func _level_paths() -> Array[String]:
	var paths: Array[String] = []
	for file_name in DirAccess.get_files_at("res://levels"):
		if file_name.get_extension().to_lower() == "txt":
			paths.append("res://levels/" + file_name)
	paths.sort()
	return paths


func test_every_level_loads() -> void:
	var paths := _level_paths()
	assert_true(paths.size() >= 3)
	for path in paths:
		var source := FileAccess.get_file_as_string(path)
		assert_true(not source.is_empty())

		var board := Level.parse(source)
		assert_true(board != null)
		assert_eq(board.size, Vector2i(20, 20))


func test_start_is_clear_and_every_bone_spot_reachable() -> void:
	for path in _level_paths():
		var source := FileAccess.get_file_as_string(path)
		var board := Level.parse(source)

		assert_true(not board.is_solid(Vector2i(7, 10)))
		assert_true(not board.is_solid(Vector2i(8, 10)))
		assert_true(not board.is_solid(Vector2i(9, 10)))
		assert_true(not board.is_solid(Vector2i(10, 10)))
		var visited := {Vector2i(10, 10): true}
		var queue: Array[Vector2i] = [Vector2i(10, 10)]
		var next_cell := 0
		while next_cell < queue.size():
			var cell := queue[next_cell]
			next_cell += 1
			for step in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
				var neighbor: Vector2i = cell + step
				if not board.is_solid(neighbor) and neighbor not in visited:
					visited[neighbor] = true
					queue.append(neighbor)
		for cell in board.tiles:
			if not board.is_solid(cell):
				assert_true(cell in visited)
