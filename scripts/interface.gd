extends CanvasLayer

onready var startButton = $bottom/startButton


func _ready():
	startButton.connect("pressed", self, "_on_start_button_pressed")

func _on_start_button_pressed():
	Global.emit_signal("startSimulate")
