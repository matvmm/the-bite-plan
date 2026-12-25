extends Node2D

func _ready():
	connect("updateSettings", self, "_on_update_settings")
	if !Global.settings["show_weather"]: return
	
	show()
	
	var allweathers: Array = []
	for i in get_children():
		i.hide()
		allweathers.append(i)
		allweathers.append(self)
	
	randomize()
	allweathers[randi() % allweathers.size()].show()

func _on_update_settings():
	_ready()
