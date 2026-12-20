extends SceneTree

const GAME_SCRIPT = preload("res://scripts/game.gd")

var failures := 0

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	_clear_save()
	var game = GAME_SCRIPT.new()
	root.add_child(game)
	await process_frame
	game._start_game("Terranie")

	game.inventory = {"Mikstura HP":7,"Odłamek Eterium":23,"Skóra bestii":19}
	game.owned_gear.clear()
	game.owned_gear.append_array(["Ostrze Wędrowca","Tunika Wędrowca","Ostrze Eterium","Pancerz Łowcy"])
	game.equipment = {"Broń":"Ostrze Eterium","Pancerz":"Pancerz Łowcy"}
	game.atk = 20
	game.defense = 9
	game.max_hp = 155.0
	game.hp = 121.0
	game.ether = 73.0
	game._save_game(true)

	var saved_file := FileAccess.open("user://aetherion_save.json",FileAccess.READ)
	var saved_data: Dictionary = JSON.parse_string(saved_file.get_as_text())
	saved_file.close()
	_check(int(saved_data.get("save_version",0)) == 8,"equipment round trip uses save schema v8")
	_check(int(saved_data.get("inventory",{}).get("Odłamek Eterium",0)) == 23,"save contains exact Eterium shard quantity")
	_check(str(saved_data.get("equipment",{}).get("Broń","")) == "Ostrze Eterium","save contains equipped weapon slot")
	_check(str(saved_data.get("equipment",{}).get("Pancerz","")) == "Pancerz Łowcy","save contains equipped armor slot")

	game.queue_free()
	await process_frame
	var restored = GAME_SCRIPT.new()
	root.add_child(restored)
	await process_frame
	restored._load_game()

	_check(int(restored.inventory.get("Mikstura HP",0)) == 7,"fresh instance restores potion quantity")
	_check(int(restored.inventory.get("Odłamek Eterium",0)) == 23,"fresh instance restores Eterium shard quantity")
	_check(int(restored.inventory.get("Skóra bestii",0)) == 19,"fresh instance restores beast hide quantity")
	_check(restored.owned_gear.has("Ostrze Eterium") and restored.owned_gear.has("Pancerz Łowcy"),"fresh instance restores owned crafted gear")
	_check(str(restored.equipment.get("Broń","")) == "Ostrze Eterium","fresh instance restores equipped weapon")
	_check(str(restored.equipment.get("Pancerz","")) == "Pancerz Łowcy","fresh instance restores equipped armor")
	_check(restored.atk == 20 and restored.defense == 9,"fresh instance rebuilds derived attack and defense exactly once")
	_check(is_equal_approx(restored.max_hp,155.0),"fresh instance rebuilds maximum HP from race and armor")
	_check(is_equal_approx(restored.hp,121.0) and is_equal_approx(restored.ether,73.0),"fresh instance restores current HP and Eterium within derived limits")

	# A malformed slot assignment must be rejected rather than applying armor as a weapon.
	var invalid_data: Dictionary = saved_data.duplicate(true)
	invalid_data["equipment"]["Broń"] = "Pancerz Łowcy"
	_write_save(invalid_data)
	restored._load_game()
	_check(str(restored.equipment.get("Broń","")) == "Ostrze Wędrowca","invalid cross-slot weapon assignment falls back safely")
	_check(str(restored.equipment.get("Pancerz","")) == "Pancerz Łowcy","valid armor slot survives malformed weapon entry")
	_check(restored.atk == 13 and restored.defense == 9,"rejected weapon does not leak attack stats and armor stats remain valid")

	# A valid item listed in an equipment slot is still rejected if the current
	# ownership list does not contain it. This prevents edited saves granting gear.
	var unowned_data: Dictionary = saved_data.duplicate(true)
	unowned_data["owned_gear"] = ["Ostrze Wędrowca","Tunika Wędrowca"]
	unowned_data["equipment"] = {"Broń":"Ostrze Eterium","Pancerz":"Tunika Wędrowca"}
	_write_save(unowned_data)
	restored._load_game()
	_check(str(restored.equipment.get("Broń","")) == "Ostrze Wędrowca","unowned but valid weapon is not restored from a current-schema save")
	_check(not restored.owned_gear.has("Ostrze Eterium"),"unowned weapon is not silently added to ownership")
	_check(restored.atk == 13 and restored.defense == 5,"unowned weapon contributes no derived combat stats")

	# A malformed ownership field must not be iterated as if it were an array.
	# Keep the equipment fallback safe instead of aborting the save load.
	var malformed_ownership_data: Dictionary = saved_data.duplicate(true)
	malformed_ownership_data["owned_gear"] = "not-an-array"
	malformed_ownership_data["equipment"] = {"Broń":"Ostrze Eterium","Pancerz":"Pancerz Łowcy"}
	_write_save(malformed_ownership_data)
	restored._load_game()
	_check(str(restored.equipment.get("Broń","")) == "Ostrze Wędrowca","malformed ownership list rejects saved weapon")
	_check(str(restored.equipment.get("Pancerz","")) == "Tunika Wędrowca","malformed ownership list rejects saved armor")
	_check(not restored.owned_gear.has("Ostrze Eterium") and not restored.owned_gear.has("Pancerz Łowcy"),"malformed ownership list cannot grant equipment")
	_check(restored.atk == 13 and restored.defense == 5,"malformed ownership list cannot inject equipment stats")

	restored.queue_free()
	await process_frame
	_clear_save()
	if failures == 0:
		print("AETHERION_EQUIPMENT_PERSISTENCE_TESTS: PASS")
		quit(0)
	else:
		push_error("AETHERION_EQUIPMENT_PERSISTENCE_TESTS: FAIL (%d checks)" % failures)
		quit(1)

func _write_save(data: Dictionary) -> void:
	var file := FileAccess.open("user://aetherion_save.json",FileAccess.WRITE)
	if file == null:
		_check(false,"test save can be written")
		return
	file.store_string(JSON.stringify(data))
	file.close()

func _clear_save() -> void:
	if FileAccess.file_exists("user://aetherion_save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://aetherion_save.json"))

func _check(condition: bool,label: String) -> void:
	if condition:
		print("PASS: " + label)
	else:
		failures += 1
		push_error("FAIL: " + label)
