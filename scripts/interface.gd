extends CanvasLayer

onready var all_control = $all
onready var startButton = $all/bottom/startButton
onready var shadow_texturerect = $shadow
onready var shader_colorrect = $shader

onready var tween = $Tween


func _ready():
	startButton.connect("pressed", self, "_on_start_button_pressed")
	
	shadow_texturerect.show()
	shader_colorrect.show()

func _on_start_button_pressed():
	Global.simulating = not Global.simulating
	if Global.simulating:
		Global.emit_signal("startSimulate")
		Global.simulating = true
		startButton.text = "STOP"
		all_control.modulate.a = 0.4
	else:
		Global.emit_signal("stopSimulate")
		Global.simulating = false
		startButton.text = "START"
		all_control.modulate.a = 1.0

func _on_stop_button_pressed():
	Global.emit_signal("stopSimulate")
	Global.simulating = false
