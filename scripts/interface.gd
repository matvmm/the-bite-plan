extends CanvasLayer

onready var startButton = $bottom/startButton
onready var stopButton = $bottom/stopButton


func _ready():
	startButton.connect("pressed", self, "_on_start_button_pressed")
	stopButton.connect("pressed", self, "_on_stop_button_pressed")

func _on_start_button_pressed():
	Global.emit_signal("startSimulate")
	Global.simulating = true

func _on_stop_button_pressed():
	Global.emit_signal("stopSimulate")
	Global.simulating = false
