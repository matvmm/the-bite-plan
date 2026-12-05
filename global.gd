extends Node

var simulating: bool = false

signal startSimulate
signal stopSimulate


func get_os():
	if OS.has_touchscreen_ui_hint():
		return "mobile"
	else:
		return "pc"

func _ready():
	if get_os() == "mobile":
		get_tree().set_screen_stretch(SceneTree.STRETCH_MODE_2D, SceneTree.STRETCH_ASPECT_EXPAND, Vector2(320, 240), 1.5)
