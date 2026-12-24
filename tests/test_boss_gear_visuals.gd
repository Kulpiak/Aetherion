extends SceneTree

const GAME_SCRIPT = preload("res://scripts/game.gd")
const GEAR_ATLAS: Texture2D = preload("res://assets/aetherion_boss_gear.svg")

var failures := 0

func _initialize() -> void:
 call_deferred("_run")

func _run() -> void:
 _check(GEAR_ATLAS != null, "boss gear atlas loads")
 if GEAR_ATLAS != null:
  _check(GEAR_ATLAS.get_size() == Vector2(384.0,128.0), "boss gear atlas has three 128px cells")
 var game = GAME_SCRIPT.new()
 root.add_child(game)
 await process_frame
 _check(game.GEAR_VISUALS.size() == 3, "all three boss rewards have integrated visual mappings")
 _check(game._boss_gear_visual_region("Rozszczepienie Geody") == Rect2(0.0,0.0,128.0,128.0), "Geode Split visual maps to atlas cell zero")
 _check(game._boss_gear_visual_region("Pancerz Żywego Splotu") == Rect2(128.0,0.0,128.0,128.0), "Living Weave armor maps to atlas cell one")
 _check(game._boss_gear_visual_region("Korona Nawałnicy") == Rect2(256.0,0.0,128.0,128.0), "Storm Crown visual maps to atlas cell two")
 _check(game.GEAR_VISUALS["Rozszczepienie Geody"]["kind"] == "weapon", "Geode Split is rendered as a weapon")
 _check(game.GEAR_VISUALS["Pancerz Żywego Splotu"]["kind"] == "armor", "Living Weave is rendered as armor")
 _check(game.GEAR_VISUALS["Korona Nawałnicy"]["kind"] == "weapon", "Storm Crown is rendered as a weapon")
 game.equipment["Broń"] = "Korona Nawałnicy"
 _check(game._has_boss_weapon_visual(), "equipped boss weapon activates character rendering")
 game.equipment["Broń"] = "Ostrze Wędrowca"
 _check(not game._has_boss_weapon_visual(), "starter weapon keeps the race-specific weapon rendering")
 game.queue_free()
 await process_frame
 if failures == 0:
  print("AETHERION_BOSS_GEAR_VISUAL_TESTS: PASS")
  quit(0)
 else:
  push_error("AETHERION_BOSS_GEAR_VISUAL_TESTS: FAIL (%d checks)" % failures)
  quit(1)

func _check(condition: bool, label: String) -> void:
 if condition:
  print("PASS: " + label)
 else:
  failures += 1
  push_error("FAIL: " + label)
