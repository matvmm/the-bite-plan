# -- global.gd --
extends Node

var ver: String = "ver1d2"



var quotaList: Array = [
	{   # index: 0   map 0 1
		"infected": 1,
		"plan points": 1,
	},
	{   # index: 1   map 1 1
		"infected": 2,
		"plan points": 4,
	},
	{   # index: 2   map 1 2
		"infected": 1,
		"plan points": 2,
	},
	{   # index: 3   map 2 1
		"infected": 2,
		"plan points": 1,
	},
	{   # index: 4   map 2 2
		"infected": 3,
		"plan points": 3,
	},
	{   # index: 5   map 3 1
		"infected": 2,
		"plan points": 1,
	},
	{   # index: 6   map 3 2
		"infected": 1,
		"plan points": 7,
	},
	{   # index: 7   map 4 1
		"infected": 1,
		"plan points": 3,
	},
	{   # index: 8   map 5 1
		"infected": 1,
		"plan points": 6,
	},
	{   # index: 9   map 5 2
		"infected": 3,
		"plan points": 10,
	},
	{   # index: 10   map 6 1
		"infected": 3,
		"plan points": 10,
	},
	{   # index: 11   map 6 2
		"infected": 3,
		"plan points": 10,
	},
	{   # index: 12   map 7 1
		"infected": 1,
		"plan points": 3,
	},
	{   # index: 13   map 8 1
		"infected": 2,
		"plan points": 3,
	},
	{   # index: 14   map 8 2
		"infected": 2,
		"plan points": 3,
	},
	{   # index: 15   map 9 1
		"infected": 0,
		"plan points": 0,
	},
]
var quotaTR: Dictionary = {
	"infected": "Infected: %d / %d",
	"plan points": "Plan points: %d / %d",
}

var simulating: bool = false
var day: int = 0
var stats: Dictionary = {
	"timeS": 0,
	"timeMS": 0,
	"total_timeS": 0,
	"total_timeMS": 0,
}

# settings
var settings: Dictionary = {
	"sound_volume": 0.0,
	"music_volume": -10.0,
	"show_weather": true,
	"show_zones": false,
	"show_blood": true,
	"show_crt_shader": true,
}
var defSettings: Dictionary = settings
signal updateSettings

# quota stats
var infected: int = 0

onready var music: AudioStreamPlayer

signal startSimulate
signal stopSimulate
signal updateQuotaStats
signal completed
signal zombieSelected
signal zombieUnselected


func next_day(with_change_scene: bool = true):
	simulating = false
	day += 1
	reset_quota_stats()
	SaveManager.set_day(Global.day)
	
	if with_change_scene:
		fade_screen(0.0, 1.0, "res://scenes/betweenDays.tscn")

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

func fade_screen(from: float, to: float, change_scene_path: String = "none", time: float = 0.5, color: Color = Color.black):
	var fade_colorrect = ColorRect.new()
	fade_colorrect.color = color
	fade_colorrect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_colorrect.set_anchors_preset(Control.PRESET_WIDE)
	
	var canvas_layer = CanvasLayer.new()
	canvas_layer.layer = 100
	get_tree().current_scene.add_child(canvas_layer)
	canvas_layer.add_child(fade_colorrect)
	
	var tween = Tween.new()
	fade_colorrect.add_child(tween)
	
	tween.interpolate_property(fade_colorrect, "modulate:a", from, to, time, Tween.TRANS_LINEAR, Tween.EASE_IN_OUT)
	tween.start()
	yield(get_tree().create_timer(time), "timeout")
	
	canvas_layer.queue_free()
	
	if change_scene_path != "none":
		get_tree().change_scene(change_scene_path)

func get_os():
	if OS.has_touchscreen_ui_hint():
		return "mobile"
	else:
		return "pc"

func _input(event):
	if   event.is_action_pressed("RESTART"):
		reset_quota_stats()
		simulating = false
		get_tree().change_scene(get_tree().current_scene.filename)
	elif event.is_action_pressed("QUIT"):
		get_tree().quit()
	if event.is_action_pressed("FULLSCREEN"):
		OS.window_fullscreen = not OS.window_fullscreen

func _ready():
	connect("updateSettings", self, "_on_update_settings")
	connect("stopSimulate", self, "reset_quota_stats")
	if get_os() == "mobile":
		get_tree().set_screen_stretch(SceneTree.STRETCH_MODE_2D, SceneTree.STRETCH_ASPECT_EXPAND, Vector2(320, 240), 1.5)
	
	music = AudioStreamPlayer.new()
	add_child(music)
	music.stream = preload("res://sounds/music1.mp3")
	music.volume_db = settings["music_volume"]
	music.play()

func _on_update_settings():
	music.volume_db = settings["music_volume"]
