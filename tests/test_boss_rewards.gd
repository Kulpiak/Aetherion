extends SceneTree

const GAME_SCRIPT = preload("res://scripts/game.gd")
var failures := 0

func _initialize() -> void:
 call_deferred("_run")

func _run() -> void:
 var rewards := [
  {"name":"Rozszczepienie Geody","boss":"Matriarcha Geody","flag":"crypt_guardian_defeated","slot":"Broń","rarity":"Epicki","atk":11,"def":0,"hp":0,"kind":"is_crypt_boss"},
  {"name":"Pancerz Żywego Splotu","boss":"Strażnik Splotu","flag":"verdant_guardian_defeated","slot":"Pancerz","rarity":"Epicki","atk":0,"def":7,"hp":55,"kind":"is_verdant_boss"},
  {"name":"Korona Nawałnicy","boss":"Władca Burzowego Kryształu","flag":"frost_guardian_defeated","slot":"Broń","rarity":"Legendarny","atk":16,"def":2,"hp":20,"kind":"is_frost_boss"}
 ]
 for reward in rewards:
  var item_name := str(reward["name"])
  var game = await _new_game()
  var stats: Dictionary = game.GEAR_STATS.get(item_name,{})
  _check(not stats.is_empty(),"boss reward exists: "+item_name)
  _check(str(stats.get("slot","")) == str(reward["slot"]),"correct equipment slot: "+item_name)
  _check(game._gear_rarity_for(item_name) == str(reward["rarity"]),"correct rarity: "+item_name)
  _check(int(stats.get("atk",0)) == int(reward["atk"]) and int(stats.get("def",0)) == int(reward["def"]) and int(stats.get("hp",0)) == int(reward["hp"]),"exact reward stats: "+item_name)

  game.started = true
  game.enemies.clear()
  var boss := {
   "name":str(reward["boss"]),
   "pos":Vector2(640.0,400.0),
   "hp":0.0,
   "max_hp":500.0,
   "damage":20.0,
   "speed":40.0,
   "alive":true,
   "type":0,
   "xp_reward":100,
   "gold_reward":50,
   "timer":0.0,
   "respawn":0.0,
   "attack_anim":0.0,
   "windup":0.0,
   "hit_flash":0.0,
   "walk_phase":0.0,
   "facing":Vector2.DOWN,
  }
  boss[str(reward["kind"])] = true
  game.enemies.append(boss)
  game._kill_enemy(0)
  _check(bool(game.get(str(reward["flag"]))),"actual boss defeat sets its persistent flag: "+item_name)
  _check(game.owned_gear.count(item_name) == 1,"actual boss defeat grants reward exactly once: "+item_name)
  _check(not game._grant_boss_gear(item_name),"duplicate grant is rejected: "+item_name)
  _check(game.owned_gear.count(item_name) == 1,"duplicate does not duplicate inventory entry: "+item_name)
  game.queue_free()
  await process_frame

  var restored = await _new_game()
  restored._load_game()
  _check(restored.owned_gear.has(item_name),"boss reward survives fresh-instance save/load: "+item_name)
  _check(bool(restored.get(str(reward["flag"]))),"boss defeat flag survives fresh-instance save/load: "+item_name)
  restored.queue_free()
  await process_frame

 var rank_game = GAME_SCRIPT.new()
 _check(rank_game._gear_rarity_rank("Korona Nawałnicy") > rank_game._gear_rarity_rank("Rozszczepienie Geody"),"legendary reward ranks above epic rewards")
 if failures == 0:
  print("AETHERION_BOSS_REWARD_TESTS: PASS")
  quit(0)
 else:
  push_error("AETHERION_BOSS_REWARD_TESTS: FAIL (%d checks)" % failures)
  quit(1)

func _new_game():
 var game = GAME_SCRIPT.new()
 root.add_child(game)
 await process_frame
 return game

func _check(condition: bool,label: String) -> void:
 if condition:
  print("PASS: "+label)
 else:
  failures += 1
  push_error("FAIL: "+label)
