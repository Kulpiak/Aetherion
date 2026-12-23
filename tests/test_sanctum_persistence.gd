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
	game.overworld_loot_drops.clear()
	game.overworld_loot_drops.append({"item":"Skóra bestii","pos":Vector2(650.0,520.0),"life":48.0})
	game.loot_drops = game.overworld_loot_drops

	_test_instance(game, "crypt", GAME_SCRIPT.CRYPT_ENTRY, GAME_SCRIPT.CRYPT_EXIT, "crypt_guardian", 311.0, Vector2(700.0, 420.0), "crypt_00", 71.0, Vector2(380.0, 290.0), "Odłamek Eterium", Vector2(718.0, 432.0), 52.0)
	_test_instance(game, "verdant", GAME_SCRIPT.VERDANT_ENTRY, GAME_SCRIPT.VERDANT_EXIT, "verdant_guardian", 417.0, Vector2(720.0, 430.0), "verdant_00", 83.0, Vector2(355.0, 315.0), "Skóra bestii", Vector2(738.0, 442.0), 41.0)
	_test_instance(game, "frost", GAME_SCRIPT.FROST_ENTRY, GAME_SCRIPT.FROST_EXIT, "frost_guardian", 523.0, Vector2(740.0, 440.0), "frost_00", 97.0, Vector2(365.0, 325.0), "Odłamek Eterium", Vector2(758.0, 452.0), 33.0)

	game.crypt_guardian_defeated = true
	game.crypt_relic_claimed = true
	game.verdant_guardian_defeated = true
	game.verdant_relic_claimed = true
	game.frost_guardian_defeated = true
	game.frost_relic_claimed = true
	# Re-enter Frost so the round-trip verifies an active instance, not the overworld.
	game.player_pos = GAME_SCRIPT.FROST_ENTRY
	game._location_interact()
	game.player_pos = Vector2(740.0, 440.0)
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
	game.queue_free()
	await process_frame
	var restored_game = GAME_SCRIPT.new()
	root.add_child(restored_game)
	await process_frame
	restored_game._load_game()

	_check(restored_game.in_frost_sanctum, "fresh game instance restores the active Frost instance")
	_check(restored_game.crypt_player_pos.is_equal_approx(GAME_SCRIPT.CRYPT_EXIT), "Crypt player position persists while outside that instance")
	_check(restored_game.verdant_player_pos.is_equal_approx(GAME_SCRIPT.VERDANT_EXIT), "Verdant player position persists while outside that instance")
	_check(restored_game.frost_player_pos.is_equal_approx(Vector2(740.0,440.0)), "Frost player position persists in the active instance")
	_check(_enemy_hp(restored_game.crypt_enemies,"crypt_guardian") == 311.0, "Crypt guardian health persists")
	_check(_enemy_hp(restored_game.verdant_enemies,"verdant_guardian") == 417.0, "Verdant guardian health persists")
	_check(_enemy_hp(restored_game.frost_enemies,"frost_guardian") == 523.0, "Frost guardian health persists")
	_check(restored_game.crypt_guardian_defeated and restored_game.crypt_relic_claimed, "Crypt guardian and relic flags persist")
	_check(restored_game.verdant_guardian_defeated and restored_game.verdant_relic_claimed, "Verdant guardian and relic flags persist")
	_check(restored_game.frost_guardian_defeated and restored_game.frost_relic_claimed, "Frost guardian and relic flags persist")
	_check(_loot_matches(restored_game.crypt_loot_drops,"Odłamek Eterium",Vector2(718.0,432.0),52.0), "Crypt loot item, position and lifetime persist")
	_check(_loot_matches(restored_game.verdant_loot_drops,"Skóra bestii",Vector2(738.0,442.0),41.0), "Verdant loot item, position and lifetime persist")
	_check(_loot_matches(restored_game.frost_loot_drops,"Odłamek Eterium",Vector2(758.0,452.0),33.0), "Frost loot item, position and lifetime persist")
	_check(_enemy_state_matches(restored_game.crypt_enemies,"crypt_00",71.0,Vector2(380.0,290.0)), "Crypt regular enemy health and position persist")
	_check(_enemy_state_matches(restored_game.verdant_enemies,"verdant_00",83.0,Vector2(355.0,315.0)), "Verdant regular enemy health and position persist")
	_check(_enemy_state_matches(restored_game.frost_enemies,"frost_00",97.0,Vector2(365.0,325.0)), "Frost regular enemy health and position persist")
	_check(is_equal_approx(float(restored_game.overworld_enemies[0].get("hp",0.0)),37.0), "overworld enemy state remains isolated")
	_check(_loot_matches(restored_game.overworld_loot_drops,"Skóra bestii",Vector2(650.0,520.0),48.0), "overworld loot remains isolated")

	restored_game.queue_free()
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

func _test_instance(game, kind: String, entry: Vector2, exit: Vector2, boss_id: String, boss_hp: float, boss_position: Vector2, enemy_id: String, enemy_hp: float, enemy_position: Vector2, loot_item: String, loot_position: Vector2, loot_life: float) -> void:
	game.player_pos = entry
	game._location_interact()
	_check(game._is_in_instance(), kind + " portal enters an instance")
	game.player_pos = boss_position
	var boss_index := _enemy_index(game.enemies,boss_id)
	_check(boss_index >= 0, kind + " guardian exists")
	if boss_index >= 0:
		var boss: Dictionary = game.enemies[boss_index]
		boss["hp"] = boss_hp
		game.enemies[boss_index] = boss
	var enemy_index := _enemy_index(game.enemies,enemy_id)
	_check(enemy_index >= 0, kind + " regular enemy exists")
	if enemy_index >= 0:
		var enemy: Dictionary = game.enemies[enemy_index]
		enemy["hp"] = enemy_hp
		enemy["pos"] = enemy_position
		game.enemies[enemy_index] = enemy
	game.loot_drops.append({"item":loot_item,"pos":loot_position,"life":loot_life})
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
	var index := _enemy_index(enemies,spawn_id)
	return float(enemies[index].get("hp",0.0)) if index >= 0 else -1.0

func _enemy_state_matches(enemies: Array, spawn_id: String, expected_hp: float, expected_position: Vector2) -> bool:
	var index := _enemy_index(enemies,spawn_id)
	if index < 0:
		return false
	var enemy: Dictionary = enemies[index]
	var restored_position: Vector2 = enemy.get("pos",Vector2.ZERO)
	return is_equal_approx(float(enemy.get("hp",0.0)),expected_hp) and restored_position.is_equal_approx(expected_position)

func _loot_matches(drops: Array, item_name: String, expected_position: Vector2, expected_life: float) -> bool:
	for drop in drops:
		if str(drop.get("item","")) == item_name:
			var position: Vector2 = drop.get("pos",Vector2.ZERO)
			if position.is_equal_approx(expected_position) and is_equal_approx(float(drop.get("life",0.0)),expected_life):
				return true
	return false

func _check(condition: bool, label: String) -> void:
	if condition:
		print("PASS: " + label)
	else:
		failures += 1
		push_error("FAIL: " + label)
