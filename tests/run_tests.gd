extends SceneTree
## Simple test runner. Run from the project folder with:
##   godot --headless --script res://tests/run_tests.gd
## Prints PASS/FAIL for each check and exits with code 1 if anything failed.

var _failed := 0
var _passed := 0


func _init() -> void:
	var economy = load("res://scripts/autoload/economy.gd").new()
	var gs_script = load("res://scripts/autoload/game_state.gd")

	# XP curve: 10 x level^2 + 40 x level
	check(economy.xp_to_next(1) == 50, "XP to level 2 is 50")
	check(economy.xp_to_next(9) == 1170, "XP from level 9 to 10 is 1,170")

	# Racket price: +10% per one owned
	check(economy.racket_price(2000, 0) == 2000, "First Newsstand costs $2,000")
	check(economy.racket_price(2000, 3) == 2600, "Fourth Newsstand costs $2,600")

	# Cash formatting
	check(economy.format_cash(1234567) == "$1,234,567", "Cash formats with commas")
	check(economy.format_cash(500) == "$500", "Small cash formats")

	# Data files load and have the expected content
	for f in ["config", "districts", "missions", "gear", "rackets", "bosses"]:
		var data = gs_script.load_json("res://data/%s.json" % f)
		check(data is Dictionary or data is Array, "data/%s.json loads" % f)
	var config: Dictionary = gs_script.load_json("res://data/config.json")
	check(int(config.start.cash) == 500, "Start cash is $500")
	var districts: Array = gs_script.load_json("res://data/districts.json")
	check(districts.size() == 7, "7 districts")
	var gear: Array = gs_script.load_json("res://data/gear.json")
	var gear_ids := gear.map(func(g): return g.id)
	var missions: Array = gs_script.load_json("res://data/missions.json")
	for m in missions:
		for need in m.needs:
			check(need in gear_ids, "Mission '%s' needs a real item (%s)" % [m.name, need])

	economy.free()
	print("\n%d passed, %d failed" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func check(ok: bool, name: String) -> void:
	if ok:
		_passed += 1
		print("PASS  " + name)
	else:
		_failed += 1
		print("FAIL  " + name)
