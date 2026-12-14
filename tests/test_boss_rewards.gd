extends SceneTree

const GAME_SCRIPT = preload("res://scripts/game.gd")
var failures := 0

func _initialize() -> void:
 call_deferred("_run")

func _run() -> void:
 var game = GAME_SCRIPT.new()
 root.add_child(game)
 await process_frame
 var rewards := [
  {"name":"Rozszczepienie Geody","boss":"Matriarcha Geody","slot":"Broń","rarity":"Epicki","atk":11,"def":0,"hp":0},
  {"name":"Pancerz Żywego Splotu","boss":"Strażnik Splotu","slot":"Pancerz","rarity":"Epicki","atk":0,"def":7,"hp":55},
  {"name":"Korona Nawałnicy","boss":"Władca Burzowego Kryształu","slot":"Broń","rarity":"Legendarny","atk":16,"def":2,"hp":20}
 ]
 for reward in rewards:
  var item_name := str(reward["name"])
  var stats: Dictionary = game.GEAR_STATS.get(item_name,{})
  _check(not stats.is_empty(),"boss reward exists: "+item_name)
  _check(str(stats.get("slot","")) == str(reward["slot"]),"correct equipment slot: "+item_name)
  _check(game._gear_rarity_for(item_name) == str(reward["rarity"]),"correct rarity: "+item_name)
  _check(int(stats.get("atk",0)) == int(reward["atk"]) and int(stats.get("def",0)) == int(reward["def"]) and int(stats.get("hp",0)) == int(reward["hp"]),"exact reward stats: "+item_name)
  _check(game._grant_boss_gear(item_name),"first boss reward is granted: "+item_name)
  _check(game.owned_gear.count(item_name) == 1,"reward is owned exactly once: "+item_name)
  _check(not game._grant_boss_gear(item_name),"duplicate grant is rejected: "+item_name)
  _check(game.owned_gear.count(item_name) == 1,"duplicate does not duplicate inventory entry: "+item_name)
 _check(game._gear_rarity_rank("Korona Nawałnicy") > game._gear_rarity_rank("Rozszczepienie Geody"),"legendary reward ranks above epic rewards")
 game.queue_free()
 await process_frame
 if failures == 0:
  print("AETHERION_BOSS_REWARD_TESTS: PASS")
  quit(0)
 else:
  push_error("AETHERION_BOSS_REWARD_TESTS: FAIL (%d checks)" % failures)
  quit(1)

func _check(condition: bool,label: String) -> void:
 if condition:
  print("PASS: "+label)
 else:
  failures += 1
  push_error("FAIL: "+label)
