extends Node2D

export(Array) var allSays = [
	{"text": "", "time": 0.0},
	{"text": "", "time": 0.0},
	{"text": "", "time": 0.0},
	{"text": "", "time": 0.0},
	{"text": "", "time": 0.0},
	{"text": "", "time": 0.0},
]

var currentSayIndex: int = 0
var isPlaying: bool = false

onready var label = $RichTextLabel
onready var timer = $Timer
onready var tween = $Tween


func _ready():
	label.modulate.a = 0.0
	
	Global.connect("stopSimulate", self, "_on_stop_simulate")
	Global.connect("startSimulate", self, "_on_start_simulate")
	timer.connect("timeout", self, "_on_timeout")

func say(sayText: String, sayTime: float = 3.0):
	timer.stop()
	label.bbcode_text = "[center]"+sayText
	
	tween.interpolate_property(label, "modulate:a", 0, 1.0, 0.2)
	tween.interpolate_property(label, "rect_position:y", -33.0+10.0, -33.0, 0.4, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.start()
	
	timer.wait_time = sayTime+0.4
	timer.start()

func _on_start_simulate():
	label.show()
	currentSayIndex = 0
	isPlaying = true
	play_next_say()

func _on_stop_simulate():
	isPlaying = false
	label.hide()

func play_next_say():
	if !isPlaying || currentSayIndex >= allSays.size(): return
	
	var say_data = allSays[currentSayIndex]
	currentSayIndex += 1
	
	say(say_data.text, say_data.time)
	yield(timer, "timeout")
	
	if isPlaying && currentSayIndex < allSays.size():
		yield(get_tree().create_timer(0.5), "timeout")
		play_next_say()

func stop_next_say():
	isPlaying = false

func _on_timeout():
	tween.interpolate_property(label, "modulate:a", label.modulate.a, 0.0, 0.2)
	tween.start()
