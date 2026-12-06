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

 game.quest = 0
 _check_journal(game, "Porozmawiaj z Kronikarzem", "oczekuje na przyjęcie", "journal shows the opening objective")
 game.quest = 1
 game.quest_kills = 3
 _check_journal(game, "Pokonaj pięć stworzeń", "3/5 stworzeń", "journal shows live hunting progress")
 game.quest = 2
 _check_journal(game, "Wróć do Kronikarza", "Postęp: ukończono", "journal directs the player to collect the reward")
 game.quest = 3
 _check_journal(game, "Zbadaj Wschodnie Ruiny", "ROZDZIAŁ I — W TOKU", "journal tracks the ruins investigation")
 game.quest = 5
 _check_journal(game, "Pokonaj Strażnika Rdzenia", "250 złota i 300 XP", "journal shows the chapter boss and its reward")
 game.quest = 6
 _check_journal(game, "Aetherion jest bezpieczne", "ROZDZIAŁ I — UKOŃCZONY", "journal marks the chapter complete")

 game.queue_free()
 await process_frame
 if failures == 0:
  print("AETHERION_QUEST_JOURNAL_TESTS: PASS")
  quit(0)
 else:
  push_error("AETHERION_QUEST_JOURNAL_TESTS: FAIL (%d checks)" % failures)
  quit(1)

func _check_journal(game, expected_title: String, expected_detail: String, label: String) -> void:
 game._show_panel("Dziennik")
 await process_frame
 var journal := game.panel.find_child("QuestJournalContent", true, false) as Label
 _check(journal != null, label + " creates journal content")
 if journal != null:
  _check(journal.text.contains(expected_title), label + " has expected objective")
  _check(journal.text.contains(expected_detail), label + " has expected progress or chapter state")

func _check(condition: bool, label: String) -> void:
 if condition:
  print("PASS: " + label)
 else:
  failures += 1
  push_error("FAIL: " + label)
