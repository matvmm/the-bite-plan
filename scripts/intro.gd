extends CanvasLayer

var messages = [
	"Was created by\nMatvey Maksimovich in just month",
	"On the Godot Engine 3.6.2-stable",
	"Not a single cat was harmed!",
	"It was others who\nsuffered because of them :)"
]
var currentMessage: int = 0

onready var label = $Label


func _ready():
	label.text = messages[currentMessage]

func _input(event):
	if event.is_pressed():
		currentMessage += 1
		
		if currentMessage == messages.size()-1:
			label.modulate = Color.red
		elif currentMessage >= messages.size():
			get_tree().change_scene("res://scenes/main.tscn")
			return
		
		label.text = messages[currentMessage]
