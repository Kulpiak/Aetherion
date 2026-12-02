extends SceneTree

const GAME_SCRIPT = preload("res://scripts/game.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	if FileAccess.file_exists("user://aetherion_save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://aetherion_save.json"))

	var game = GAME_SCRIPT.new()
	root.add_child(game)
	await process_frame
	game._start_game("Terranie")

	_check(game.kills == 0 and game.quest_kills == 0, "new game initializes lifetime and quest counters separately")
	game.kills = 17
	game._quest_interact()
	_check(game.quest == 1, "Kronikarz starts the first hunting objective")
	_check(game.kills == 17, "starting a quest does not erase lifetime defeats")
	_check(game.quest_kills == 0, "starting a quest resets only its objective progress")

	game.quest_kills = 4
	game._update_hud()
	_check(game.quest_label.text.contains("4/5"), "HUD displays the dedicated quest counter")
	game.enemies.append(_test_enemy(game.player_pos + Vector2(32.0, 0.0)))
	game._kill_enemy(game.enemies.size() - 1)
	_check(game.kills == 18, "defeating a creature increments lifetime defeats")
	_check(game.quest_kills == 5, "defeating a creature increments active hunting progress")
	_check(game.quest == 2, "fifth objective defeat completes the hunting step")

	game.quest = 2
	game.enemies.append(_test_enemy(game.player_pos + Vector2(32.0, 0.0)))
	game._kill_enemy(game.enemies.size() - 1)
	_check(game.kills == 19, "lifetime defeats continue after the objective is complete")
	_check(game.quest_kills == 5, "completed objective progress remains capped")

	_test_v7_migration(game)
	_test_v8_round_trip(game)

	game.queue_free()
	await process_frame
	if FileAccess.file_exists("user://aetherion_save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://aetherion_save.json"))

	if failures == 0:
		print("AETHERION_QUEST_PROGRESS_TESTS: PASS")
		quit(0)
	else:
		push_error("AETHERION_QUEST_PROGRESS_TESTS: FAIL (%d checks)" % failures)
		quit(1)

func _test_v7_migration(game) -> void:
	var legacy_save := {
		"save_version": 7,
		"race": "Terranie",
		"pos": [480.0, 380.0],
		"level": 1,
		"xp": 0,
		"gold": 25,
		"kills": 3,
		"quest": 1,
		"hp": 125.0,
		"ether": 90.0,
		"inventory": {"Mikstura HP": 3, "Odłamek Eterium": 0, "Skóra bestii": 0},
		"equipment": {"Broń": "Ostrze Wędrowca", "Pancerz": "Tunika Wędrowca"},
		"owned_gear": ["Ostrze Wędrowca", "Tunika Wędrowca"]
	}
	_write_save(legacy_save)
	game._load_game()
	_check(game.kills == 3, "v7 migration preserves the legacy kill count")
	_check(game.quest_kills == 3, "v7 migration recovers active quest progress from the legacy counter")

func _test_v8_round_trip(game) -> void:
	game.quest = 1
	game.kills = 29
	game.quest_kills = 4
	game._save_game(true)
	game.kills = 0
	game.quest_kills = 0
	game._load_game()
	_check(game.kills == 29, "v8 save/load preserves lifetime defeats")
	_check(game.quest_kills == 4, "v8 save/load preserves active quest progress")
	var saved_data = JSON.parse_string(FileAccess.get_file_as_string("user://aetherion_save.json"))
	_check(typeof(saved_data) == TYPE_DICTIONARY and int(saved_data.get("save_version", 0)) == 8, "new saves use version 8")

func _test_enemy(position: Vector2) -> Dictionary:
	return {
		"name": "Testowy Zwiadowca",
		"pos": position,
		"hp": 1.0,
		"max_hp": 1.0,
		"damage": 1.0,
		"speed": 0.0,
		"alive": true,
		"type": 0,
		"xp_reward": 0,
		"gold_reward": 0
	}

func _write_save(data: Dictionary) -> void:
	var file := FileAccess.open("user://aetherion_save.json", FileAccess.WRITE)
	if file == null:
		_check(false, "test save file can be opened")
		return
	file.store_string(JSON.stringify(data))
	file.close()

func _check(condition: bool, label: String) -> void:
	if condition:
		print("PASS: " + label)
	else:
		failures += 1
		push_error("FAIL: " + label)
