# -- global.gd --
extends Node

var quotaList: Array = [
	{   # index: 0
		"infected": 2,
		"plan points": 3,
	},
	{   # index: 1
		"infected": 1,
		"plan points": 2,
	},
]
var quotaTR: Dictionary = {
	"infected": "Infected: %d / %d",
	"plan points": "Plan points: %d / %d",
}

var simulating: bool = false
var day: int = 1

# quota stats
var infected: int = 0

signal startSimulate
signal stopSimulate
signal updateQuotaStats
signal completed
signal zombieSelected
signal zombieUnselected


func next_day():
	simulating = false
	day += 1
	reset_quota_stats()
	
	get_tree().change_scene("res://scenes/betweenDays.tscn")

func reset_quota_stats():
	infected = 0
	
	emit_signal("updateQuotaStats")

func get_current_quota_states():
	var current = {
		"infected": infected,
		"plan points": get_tree().get_nodes_in_group("plan point").size(),
	}
	return current

func check_quota_done(index: int):
	var current = get_current_quota_states()
	var completed: int = 0
	for i in current.keys():
		match i:
			"infected":
				if current["infected"] >= quotaList[index]["infected"]:
					completed += 1
			"plan points":
				if current["plan points"] <= quotaList[index]["plan points"] && current["plan points"] > 0:
					completed += 1
	
	return true if completed >= current.size() else false

func check_quota_option_done(index: int, option: String):
	var current = get_current_quota_states()
	var target = quotaList[index]
	
	if !current.has(option) || !target.has(option): return false
	
	match option:
		"infected":
			return current["infected"] >= target["infected"]
		"plan points":
			return current["plan points"] <= target["plan points"] && current["plan points"] > 0

func get_os():
	if OS.has_touchscreen_ui_hint():
		return "mobile"
	else:
		return "pc"

func _ready():
	connect("stopSimulate", self, "reset_quota_stats")
	if get_os() == "mobile":
		get_tree().set_screen_stretch(SceneTree.STRETCH_MODE_2D, SceneTree.STRETCH_ASPECT_EXPAND, Vector2(320, 240), 1.5)
