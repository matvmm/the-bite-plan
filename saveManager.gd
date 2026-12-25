extends Node

const SAVE_PATH = "user://save.cfg"

var data = {
	"day": 0,
	"total_timeS": 0,
	"total_timeMS": 0,
	"settings": Global.settings,
}


func _ready():
	load_game()

func save_game():
	var config = ConfigFile.new()
	
	config.set_value("general", "day", data.day)
	config.set_value("general", "total_timeS", data.total_timeS)
	config.set_value("general", "total_timeMS", data.total_timeMS)
	config.set_value("general", "settings", data.settings)
	
	var err = config.save(SAVE_PATH)
	if err != OK:
		print("Save failed: ", err)
		return
	
	print("Game saved!")

func load_game():
	var config = ConfigFile.new()
	var err = config.load(SAVE_PATH)
	
	if err != OK:
		print("No save found, using defaults!")
		return
	
	data.day = config.get_value("general", "day", 0)
	data.total_timeS = config.get_value("general", "total_timeS", 0)
	data.total_timeMS = config.get_value("general", "total_timeMS", 0)
	data.settings = config.get_value("general", "settings", Global.settings)
	
	apply_saves()
	print("Game loaded!")
	print(data)

func reset_saves():
	var config = ConfigFile.new()
	
	set_day(0)
	config.set_value("general", "total_timeS", 0)
	config.set_value("general", "total_timeMS", 0)
	config.set_value("general", "settings", Global.defSettings)
	
	var err = config.save(SAVE_PATH)
	if err != OK:
		print("Reset failed: ", err)
		return
	
	get_tree().change_scene("res://scenes/resetsaves.tscn")
	print("Game reseted!")

func set_day(day: int):
	data.day = day
	data.total_timeS = Global.stats["total_timeS"]
	data.total_timeMS = Global.stats["total_timeMS"]
	save_game()

func apply_saves():
	Global.day = data.day
	Global.settings = data.settings
	Global.stats["total_timeS"] = data.total_timeS
	Global.stats["total_timeMS"] = data.total_timeMS
