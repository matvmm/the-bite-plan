extends CanvasLayer

var messages = [
	"Created by\nMatvey Maksimovich\nin just a month",
	"Made with\nGodot Engine 3.6.2-stable",
	"Not a single cat was harmed!",
	"The others suffered\nbecause of them :)"
]
var currentMessage: int = 0
var can_show_messages: bool = false

onready var label = $Label
onready var settings = $settings
onready var stats_label = $stats


func _ready():
	SaveManager.load_game()
	stats_label.text = (
		"Day " + str(Global.day) + "; " +
		"Total Time: " + str(Global.stats["total_timeS"])+"."+str(Global.stats["total_timeMS"])+"s"
	)
	settings.connect("done", self, "show_messages")

func show_messages():
	can_show_messages = true
	label.show()
	settings.hide()
	label.text = messages[currentMessage]

func _input(event):
	if !can_show_messages: return
	
	if event.is_pressed():
		currentMessage += 1
		
		if currentMessage == messages.size()-1:
			label.modulate = Color.red
		elif currentMessage >= messages.size():
			get_tree().change_scene("res://scenes/main.tscn")
			return
		
		label.text = messages[currentMessage]
