extends SceneTree

const GAME_SCRIPT = preload("res://scripts/game.gd")

var failures := 0

func _initialize() -> void:
 call_deferred("_run_tests")

func _run_tests() -> void:
 var game = GAME_SCRIPT.new()
 root.add_child(game)
 await process_frame
 game.set_process(false)

 _check(game._player_walk_frame(false,0.0) == 0, "idle uses the standing frame")
 _check(game._player_walk_frame(false,3.8) == 0, "idle does not advance the walk cycle")
 _check(game._player_walk_frame(true,0.0) == 0, "walk cycle starts on frame zero")
 _check(game._player_walk_frame(true,2.0) == 1, "walk cycle advances to frame one")
 _check(game._player_walk_frame(true,4.0) == 0, "walk cycle loops to frame zero")
 _check(game._player_walk_frame(true,-2.0) == 0, "negative phase is handled safely")

 _check(game._player_attack_offset(0.0,Vector2.RIGHT).length() < 0.001, "attack lunge is neutral at wind-up")
 _check(game._player_attack_offset(1.0,Vector2.RIGHT).length() < 0.001, "attack lunge settles at recovery")
 _check(absf(game._player_attack_offset(0.5,Vector2.RIGHT).x-7.5) < 0.001, "right attack lunges forward")
 _check(absf(game._player_attack_offset(0.5,Vector2.LEFT).x+7.5) < 0.001, "left attack lunges forward")
 _check(absf(game._player_attack_offset(0.5,Vector2.UP).y+7.5) < 0.001, "up attack lunges forward")
 _check(absf(game._player_attack_offset(0.5,Vector2.DOWN).y-7.5) < 0.001, "down attack lunges forward")
 _check(game._player_attack_offset(0.5,Vector2.ZERO) == Vector2.ZERO, "zero facing cannot create a lunge")
 _check(game._player_attack_offset(1.5,Vector2.RIGHT).length() < 0.001, "attack progress is clamped")

 _check(absf(game._player_attack_tilt(0.0,Vector2.RIGHT)) < 0.001, "attack tilt is neutral at wind-up")
 _check(absf(game._player_attack_tilt(1.0,Vector2.RIGHT)) < 0.001, "attack tilt is neutral at recovery")
 _check(game._player_attack_tilt(0.5,Vector2.RIGHT) > 0.07, "right attack leans into the strike")
 _check(game._player_attack_tilt(0.5,Vector2.LEFT) < -0.07, "left attack mirrors the body lean")
 _check(game._player_attack_tilt(0.5,Vector2.ZERO) == 0.0, "zero facing cannot rotate the body")
 _check(absf(game._player_attack_tilt(0.5,Vector2.UP)) <= 0.075, "vertical attack tilt stays within the safe limit")
 _check(absf(game._player_attack_tilt(0.5,Vector2(1.0,1.0))) <= 0.075, "diagonal attack tilt stays within the safe limit")

 game.queue_free()
 await process_frame

 if failures == 0:
  print("AETHERION_PLAYER_ANIMATION_TESTS: PASS")
  quit(0)
 else:
  push_error("AETHERION_PLAYER_ANIMATION_TESTS: FAIL (%d checks)" % failures)
  quit(1)

func _check(condition: bool, label: String) -> void:
 if condition:
  print("PASS: " + label)
 else:
  failures += 1
  push_error("FAIL: " + label)
