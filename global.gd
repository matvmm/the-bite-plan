extends Node

var simulating: bool = false

signal startSimulate
signal stopSimulate


func get_os():
	if OS.has_touchscreen_ui_hint():
		return "mobile"
	else:
		return "pc"
