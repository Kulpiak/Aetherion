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
 var geode_preview: TextureRect = game._create_gear_preview("Rozszczepienie Geody")
 _check(geode_preview != null, "Geode Split has an inventory preview")
 _check(geode_preview.texture is AtlasTexture, "inventory preview uses an atlas texture")
 _check((geode_preview.texture as AtlasTexture).region == Rect2(0.0,0.0,128.0,128.0), "Geode Split preview selects the first atlas cell")
 var armor_preview: TextureRect = game._create_gear_preview("Pancerz Żywego Splotu")
 _check(armor_preview != null and (armor_preview.texture as AtlasTexture).region == Rect2(128.0,0.0,128.0,128.0), "Living Weave armor preview selects its atlas cell")
 var storm_preview: TextureRect = game._create_gear_preview("Korona Nawałnicy")
 _check(storm_preview != null and (storm_preview.texture as AtlasTexture).region == Rect2(256.0,0.0,128.0,128.0), "Storm Crown preview selects its atlas cell")
 var geode_frame: PanelContainer = game._create_gear_preview_frame("Rozszczepienie Geody")
 var geode_frame_style := geode_frame.get_theme_stylebox("panel") as StyleBoxFlat
 _check(geode_frame_style.border_color.is_equal_approx(game._gear_rarity_color("Rozszczepienie Geody")), "epic preview frame uses the epic rarity color")
 var storm_frame: PanelContainer = game._create_gear_preview_frame("Korona Nawałnicy")
 var storm_frame_style := storm_frame.get_theme_stylebox("panel") as StyleBoxFlat
 _check(storm_frame_style.border_color.is_equal_approx(game._gear_rarity_color("Korona Nawałnicy")), "legendary preview frame uses the legendary rarity color")
 _check(game._create_gear_preview_frame("Ostrze Wędrowca") == null, "starter gear has no boss rarity frame")
 _check(game._create_gear_preview("Ostrze Wędrowca") == null, "starter gear keeps its existing inventory presentation")
 var epic_label: Label = game._create_gear_rarity_label("Rozszczepienie Geody")
 _check(epic_label != null, "epic gear has a dedicated rarity label")
 _check(epic_label.text == "EPICKI  ·  BROŃ", "epic rarity label identifies rarity and slot")
 _check(epic_label.get_theme_color("font_color").is_equal_approx(game._gear_rarity_color("Rozszczepienie Geody")), "epic rarity label uses the shared rarity color")
 var legendary_label: Label = game._create_gear_rarity_label("Korona Nawałnicy")
 _check(legendary_label.text == "LEGENDARNY  ·  BROŃ", "legendary rarity label identifies rarity and slot")
 _check(legendary_label.get_theme_color("font_color").is_equal_approx(game._gear_rarity_color("Korona Nawałnicy")), "legendary rarity label uses the shared rarity color")
 _check(game._create_gear_rarity_label("Mikstura HP") == null, "consumables do not receive equipment rarity labels")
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
