extends "res://tests/test_case.gd"

const LEVEL_PATHS := [
	"res://levels/level_1.txt",
	"res://levels/level_2.txt",
	"res://levels/level_3.txt",
]


func test_every_level_loads() -> void:
	for path in LEVEL_PATHS:
		var source := FileAccess.get_file_as_string(path)
		assert_true(not source.is_empty())

		var board := Level.parse(source)
		assert_true(board != null)
		assert_eq(board.size, Vector2i(20, 20))


func test_snake_start_is_clear_in_every_level() -> void:
	for path in LEVEL_PATHS:
		var source := FileAccess.get_file_as_string(path)
		var board := Level.parse(source)

		assert_true(not board.is_solid(Vector2i(7, 10)))
		assert_true(not board.is_solid(Vector2i(8, 10)))
		assert_true(not board.is_solid(Vector2i(9, 10)))
		assert_true(not board.is_solid(Vector2i(10, 10)))
