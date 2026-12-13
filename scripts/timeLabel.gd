extends Label

var timeMS: int = 0
var timeS: int = 0

onready var timer = $Timer


func _ready():
	timer.connect("timeout", self, "_on_timeout")
	Global.connect("startSimulate", self, "start_counters")
	Global.connect("stopSimulate", self, "reset_counters")
	Global.connect("completed", self, "stop_counters")
	reset_counters()

func start_counters():
	timer.start()
	show()

func stop_counters():
	timer.stop()

func reset_counters():
	timer.stop()
	timeMS = 0
	timeS = 0
	hide()

func _on_timeout():
	timeMS += 1
	if timeMS > 9:
		timeS += 1
		timeMS = 0
	
	text = str(timeS) + "." + str(timeMS) + " s"
