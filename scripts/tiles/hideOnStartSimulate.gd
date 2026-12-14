extends Node2D


func _ready():
	Global.connect("startSimulate", self, "_on_start_simulate")
	Global.connect("stopSimulate", self, "_on_stop_simulate")

func _on_start_simulate():
	hide()
func _on_stop_simulate():
	show()
