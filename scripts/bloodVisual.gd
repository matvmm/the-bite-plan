extends Node2D

export(Color) var color = Color.red

onready var sprite = $Sprite
onready var cpu_particles = $CPUParticles2D
onready var tween = $Tween


func _ready():
	if !Global.settings["show_blood"]:
		queue_free()
		return
	
	randomize()
	Global.connect("stopSimulate", self, "_on_stop_simulate")
	
	sprite.modulate = color
	cpu_particles.color = color
	cpu_particles.restart()
	tween.interpolate_property(sprite, "modulate:a", 0.0, 0.9, 0.2)
	tween.interpolate_property(sprite, "scale", Vector2.ONE*2.0, Vector2.ONE*rand_range(1.0, 1.75), 0.4, Tween.TRANS_CUBIC, Tween.EASE_OUT)
	tween.start()

func _on_stop_simulate():
	queue_free()
