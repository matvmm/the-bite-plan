extends Control

onready var pause_button = $"../all/top/pause_button"
onready var settings = $settings


func _ready():
	settings.connect("done", self, "unpause")
	pause_button.connect("pressed", self, "pause")

func unpause():
	get_tree().paused = false
	hide()
func pause():
	get_tree().paused = true
	show()

func _input(event):
	if Input.is_action_pressed("PAUSE"):
		if get_tree().paused: unpause()
		else: pause()
