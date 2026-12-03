extends "res://tests/test_case.gd"


func test_scene_shows_score_crash_and_restart_after_input() -> void:
	var game := _new_game()
	assert_eq(game.score_label.text, "Bones: 0")
	assert_eq(game.level_label.text, "Level: 1/3 Press n to next")
	assert_true("Press an arrow key" in game.message_label.text)
	game._process(0.11)
	assert_eq(game.session.dragon.body[0], Vector2i(10, 10))

	game.session.food = Vector2i(11, 10)
	game._unhandled_input(_key(KEY_RIGHT))
	assert_true(game.start_player.playing)
	game._process(0.11)
	assert_eq(game.session.score, 1)
	assert_eq(game.score_label.text, "Bones: 1")
	assert_eq(game.level_label.text, "Level: 1/3 Press n to next")
	assert_eq(game.session.dragon.body.size(), 5)
	assert_true(game.eat_player.playing)

	for i in 8:
		game._process(0.11)
	assert_true(game.session.over)
	assert_true("Game over! Score: 1" in game.message_label.text)
	assert_eq(game.session.dragon.body[0], Vector2i(18, 10))
	assert_true(game.crash_player.playing)

	game._unhandled_input(_key(KEY_SPACE))
	assert_true(not game.session.over)
	assert_true(not game.session.started)
	assert_eq(game.score_label.text, "Bones: 0")
	assert_eq(game.level_label.text, "Level: 1/3 Press n to next")
	assert_true("Press an arrow key" in game.message_label.text)
	game._process(0.11)
	assert_eq(game.session.dragon.body[0], Vector2i(10, 10))
	game.queue_free()
	await Engine.get_main_loop().process_frame


func test_turn_sound_follows_actual_turns_not_ignored_keys() -> void:
	var game := _new_game()
	game.session.food = Vector2i(1, 1)
	game._unhandled_input(_key(KEY_RIGHT))
	game._process(0.11)
	assert_true(not game.turn_player.playing)
	game._unhandled_input(_key(KEY_UP))
	assert_true(not game.turn_player.playing)
	game._process(0.11)
	assert_eq(game.session.dragon.heading, Vector2i.UP)
	assert_true(game.turn_player.playing)
	game.turn_player.stop()
	game._unhandled_input(_key(KEY_UP))
	game._unhandled_input(_key(KEY_DOWN))
	game._process(0.11)
	assert_true(not game.turn_player.playing)
	game.queue_free()
	await Engine.get_main_loop().process_frame


func test_turn_into_wall_plays_only_crash_sound_once() -> void:
	var game := _new_game()
	game.session.food = Vector2i(1, 1)
	game.session.board.tiles[Vector2i(10, 9)] = "wall"
	game._unhandled_input(_key(KEY_UP))
	game._process(0.11)
	assert_true(game.session.over)
	assert_true(game.crash_player.playing)
	assert_true(not game.turn_player.playing)
	game.crash_player.stop()
	game._unhandled_input(_key(KEY_LEFT))
	game._process(0.11)
	assert_true(not game.crash_player.playing)
	assert_true(not game.turn_player.playing)
	game.queue_free()
	await Engine.get_main_loop().process_frame


func test_turn_sound_stays_connected_after_restart_and_level_change() -> void:
	var game := _new_game()
	game.session.over = true
	game._unhandled_input(_key(KEY_SPACE))
	game._unhandled_input(_key(KEY_UP))
	game._process(0.11)
	assert_true(game.turn_player.playing)
	game.turn_player.stop()
	game._unhandled_input(_key(KEY_N))
	game._unhandled_input(_key(KEY_UP))
	game._process(0.11)
	assert_true(game.turn_player.playing)
	game.queue_free()
	await Engine.get_main_loop().process_frame


func test_n_cycles_all_three_levels_and_resets_to_waiting() -> void:
	var game := _new_game()
	assert_eq(game.level_paths.size(), 3)
	assert_eq(game.current_level, 0)
	assert_eq(game.level_label.text, "Level: 1/3 Press n to next")
	assert_true(not game.session.board.is_solid(Vector2i(5, 3)))
	game._unhandled_input(_key(KEY_RIGHT))
	game._process(0.11)
	game._unhandled_input(_key(KEY_N))
	assert_eq(game.current_level, 1)
	assert_eq(game.level_label.text, "Level: 2/3 Press n to next")
	assert_true(game.session.board.is_solid(Vector2i(5, 3)))
	assert_true(not game.session.started)
	assert_eq(game.session.dragon.body[0], Vector2i(10, 10))
	await Engine.get_main_loop().process_frame
	game._unhandled_input(_key(KEY_N))
	assert_eq(game.current_level, 2)
	assert_eq(game.level_label.text, "Level: 3/3 Press n to next")
	assert_true(game.session.board.is_solid(Vector2i(2, 2)))
	await Engine.get_main_loop().process_frame
	game._unhandled_input(_key(KEY_N))
	assert_eq(game.current_level, 0)
	assert_eq(game.level_label.text, "Level: 1/3 Press n to next")
	assert_true(not game.session.board.is_solid(Vector2i(5, 3)))
	game.queue_free()
	await Engine.get_main_loop().process_frame


func _new_game() -> Node3D:
	var game: Node3D = load("res://main.tscn").instantiate()
	Engine.get_main_loop().root.add_child(game)
	return game


func _key(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	return event
