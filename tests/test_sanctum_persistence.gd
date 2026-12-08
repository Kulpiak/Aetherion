extends SceneTree

const GAME_SCRIPT = preload("res://scripts/game.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var game = GAME_SCRIPT.new()
	root.add_child(game)
	await process_frame
	game._start_game("Terranie")

	game.player_pos = Vector2(510.0, 420.0)
	var world_enemy: Dictionary = game.enemies[0]
	world_enemy["hp"] = 37.0
	world_enemy["pos"] = Vector2(620.0, 510.0)
	game.enemies[0] = world_enemy
	game.overworld_loot_drops = [{"item":"Skóra bestii","pos":Vector2(650.0,520.0),"life":48.0}]
	game.loot_drops = game.overworld_loot_drops

	_test_instance(game, "crypt", GAME_SCRIPT.CRYPT_ENTRY, GAME_SCRIPT.CRYPT_EXIT, "crypt_guardian", 311.0, Vector2(700.0, 420.0))
	_test_instance(game, "verdant", GAME_SCRIPT.VERDANT_ENTRY, GAME_SCRIPT.VERDANT_EXIT, "verdant_guardian", 417.0, Vector2(720.0, 430.0))
	_test_instance(game, "frost", GAME_SCRIPT.FROST_ENTRY, GAME_SCRIPT.FROST_EXIT, "frost_guardian", 523.0, Vector2(740.0, 440.0))

	game._save_game(true)
	game.crypt_player_pos = GAME_SCRIPT.CRYPT_START
	game.verdant_player_pos = GAME_SCRIPT.VERDANT_START
	game.frost_player_pos = GAME_SCRIPT.FROST_START
	game.crypt_enemies.clear()
	game.verdant_enemies.clear()
	game.frost_enemies.clear()
	game.crypt_loot_drops.clear()
	game.verdant_loot_drops.clear()
	game.frost_loot_drops.clear()
	game._load_game()

	_check(game.in_frost_sanctum, "reload restores the active Frost instance")
	_check(game.crypt_player_pos.is_equal_approx(Vector2(700.0,420.0)), "Crypt player position persists while outside that instance")
	_check(game.verdant_player_pos.is_equal_approx(Vector2(720.0,430.0)), "Verdant player position persists while outside that instance")
	_check(game.frost_player_pos.is_equal_approx(Vector2(740.0,440.0)), "Frost player position persists in the active instance")
	_check(_enemy_hp(game.crypt_enemies,"crypt_guardian") == 311.0, "Crypt guardian health persists")
	_check(_enemy_hp(game.verdant_enemies,"verdant_guardian") == 417.0, "Verdant guardian health persists")
	_check(_enemy_hp(game.frost_enemies,"frost_guardian") == 523.0, "Frost guardian health persists")
	_check(game.crypt_loot_drops.size() == 1, "Crypt loot persists independently")
	_check(game.verdant_loot_drops.size() == 1, "Verdant loot persists independently")
	_check(game.frost_loot_drops.size() == 1, "Frost loot persists independently")
	_check(is_equal_approx(float(game.overworld_enemies[0].get("hp",0.0)),37.0), "overworld enemy state remains isolated")
	_check(game.overworld_loot_drops.size() == 1, "overworld loot remains isolated")

	game.queue_free()
	await process_frame
	var save_path := ProjectSettings.globalize_path("user://aetherion_save.json")
	if FileAccess.file_exists("user://aetherion_save.json"):
		DirAccess.remove_absolute(save_path)
	if failures == 0:
		print("AETHERION_SANCTUM_PERSISTENCE_TESTS: PASS")
		quit(0)
	else:
		push_error("AETHERION_SANCTUM_PERSISTENCE_TESTS: FAIL (%d checks)" % failures)
		quit(1)

func _test_instance(game, kind: String, entry: Vector2, exit: Vector2, boss_id: String, boss_hp: float, position: Vector2) -> void:
	game.player_pos = entry
	game._location_interact()
	_check(game._is_in_instance(), kind + " portal enters an instance")
	game.player_pos = position
	var boss_index := _enemy_index(game.enemies, boss_id)
	_check(boss_index >= 0, kind + " guardian exists")
	if boss_index >= 0:
		var boss: Dictionary = game.enemies[boss_index]
		boss["hp"] = boss_hp
		game.enemies[boss_index] = boss
	game.loot_drops.append({"item":"Odłamek Eterium","pos":position + Vector2(18.0,12.0),"life":52.0})
	game._save_game(true)
	game.player_pos = exit
	game._location_interact()
	_check(not game._is_in_instance(), kind + " exit returns to overworld")

func _enemy_index(enemies: Array, spawn_id: String) -> int:
	for index in range(enemies.size()):
		if str(enemies[index].get("spawn_id","")) == spawn_id:
			return index
	return -1

func _enemy_hp(enemies: Array, spawn_id: String) -> float:
	var index := _enemy_index(enemies, spawn_id)
	return float(enemies[index].get("hp",0.0)) if index >= 0 else -1.0

func _check(condition: bool, label: String) -> void:
	if condition:
		print("PASS: " + label)
	else:
		failures += 1
		push_error("FAIL: " + label)
