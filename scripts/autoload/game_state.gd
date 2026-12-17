extends Node
## GameState: holds the player's stats and the game's content data.
## Stage 1: loads starting numbers and content from data/*.json.
## Stage 2 adds real stat changes, timers and saving.

signal stats_changed

const DATA_DIR := "res://data/"

var config: Dictionary = {}
var districts: Array = []
var missions: Array = []
var gear: Array = []
var rackets: Array = []
var bosses: Array = []

# Player stats
var cash: int = 0
var bank: int = 0
var energy: int = 0
var max_energy: int = 0
var stamina: int = 0
var max_stamina: int = 0
var health: int = 0
var max_health: int = 0
var attack: int = 0
var defense: int = 0
var level: int = 1
var xp: int = 0
var crew: int = 1
var favors: int = 0

## The last mission the player ran (used by Enter / "repeat last mission").
var last_mission_id: String = ""


func _ready() -> void:
	load_content()
	new_game()


func load_content() -> void:
	config = load_json(DATA_DIR + "config.json")
	districts = load_json(DATA_DIR + "districts.json")
	missions = load_json(DATA_DIR + "missions.json")
	gear = load_json(DATA_DIR + "gear.json")
	rackets = load_json(DATA_DIR + "rackets.json")
	bosses = load_json(DATA_DIR + "bosses.json")


## Sets every stat to the starting numbers from config.json.
func new_game() -> void:
	var s: Dictionary = config.get("start", {})
	cash = int(s.get("cash", 500))
	bank = 0
	max_energy = int(s.get("energy", 10))
	energy = max_energy
	max_stamina = int(s.get("stamina", 5))
	stamina = max_stamina
	max_health = int(s.get("health", 100))
	health = max_health
	attack = int(s.get("attack", 1))
	defense = int(s.get("defense", 1))
	level = int(s.get("level", 1))
	crew = int(s.get("crew", 1))
	favors = int(s.get("favors", 0))
	xp = 0
	last_mission_id = ""
	stats_changed.emit()


## Reads a JSON file and returns its contents (Dictionary or Array).
static func load_json(path: String) -> Variant:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		push_error("Could not open %s" % path)
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed == null:
		push_error("Bad JSON in %s" % path)
		return {}
	return parsed


## The player's rank title for their level (e.g. "Street Thug", "Capo", "Don").
func rank_title() -> String:
	var title := "Street Thug"
	for r in config.get("ranks", []):
		if level >= int(r.level):
			title = r.title
	return title
