extends SceneTree

const GAME_SCRIPT = preload("res://scripts/game.gd")
var failures := 0

func _initialize() -> void:
 call_deferred("_run")

func _run() -> void:
 var game = GAME_SCRIPT.new()
 root.add_child(game)
 await process_frame
 var rarity_names := ["Pospolity","Niepospolity","Rzadki","Epicki","Legendarny"]
 var ranks := []
 for rarity in rarity_names:
  var presentation: Dictionary = game.RARITY_PRESENTATION.get(rarity,{})
  _check(not presentation.is_empty(),"rarity tier exists: "+rarity)
  ranks.append(int(presentation.get("rank",0)))
 _check(ranks == [1,2,3,4,5],"rarity tiers have stable ascending ranks")
 _check(game._gear_rarity_for("Ostrze Wędrowca") == "Pospolity","starter weapon is common")
 _check(game._gear_rarity_for("Tunika Wędrowca") == "Pospolity","starter armor is common")
 _check(game._gear_rarity_for("Ostrze Eterium") == "Rzadki","crafted Etherium blade is rare")
 _check(game._gear_rarity_for("Pancerz Łowcy") == "Rzadki","Hunter armor is rare")
 _check(game._gear_rarity_rank("Ostrze Eterium") > game._gear_rarity_rank("Ostrze Wędrowca"),"rare gear ranks above starter gear")
 _check(game._gear_rarity_color("Ostrze Eterium") != game._gear_rarity_color("Ostrze Wędrowca"),"rarity tiers use distinct UI colors")
 _check(game.GEAR_STATS.size() == game.GEAR_RARITY.size(),"every current gear item has rarity metadata")
 game.queue_free()
 await process_frame
 if failures == 0:
  print("AETHERION_GEAR_RARITY_TESTS: PASS")
  quit(0)
 else:
  push_error("AETHERION_GEAR_RARITY_TESTS: FAIL (%d checks)" % failures)
  quit(1)

func _check(condition: bool,label: String) -> void:
 if condition:
  print("PASS: "+label)
 else:
  failures += 1
  push_error("FAIL: "+label)
