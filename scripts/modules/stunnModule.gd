# -- stunnModule.gd -- #
# |- Area2D
# |-|- CollisionShape2D
# |- Tween
# |- sound (AudioStreamPlayer2D)
extends Node2D

export(String) var stunnTo1 = "zombie"
export(String) var stunnTo2 = "human"

var alreadyStunn: bool = false

onready var area = $Area2D
onready var collision_shape = $Area2D/CollisionShape2D
onready var sound = $sound
onready var tween = $Tween
onready var host: Node2D = get_parent()


func _ready():
	area.connect("body_entered", self, "_on_body_entered")
	Global.connect("startSimulate", self, "_on_start_simulate")
	Global.connect("stopSimulate", self, "_on_stop_simulate")

func _on_body_entered(body: Node2D):
	if body.is_in_group(stunnTo1) || body.is_in_group(stunnTo2):
		stunn(body)

func stunn(body: Node2D):
	if alreadyStunn || !Global.simulating: return
	alreadyStunn = true
	
	if body.has_node("movementModule"):
		body.get_node("movementModule").stop_movement()
	
	sound.volume_db = Global.settings["sound_volume"]
	sound.play()
	
	host.get_node("Sprite").z_index = 1
	tween.interpolate_property(host.get_node("Sprite"), "global_position", host.get_node("Sprite").global_position, body.global_position-Vector2(0.0, 11.0), 0.2, Tween.TRANS_BACK, Tween.EASE_OUT)
	tween.interpolate_property(host.get_node("shadowSprite"), "modulate:a", host.get_node("Sprite").modulate.a, 0.0, 0.2, Tween.TRANS_BACK, Tween.EASE_OUT)
	tween.interpolate_property(host.get_node("Sprite"), "rotation_degrees", host.get_node("Sprite").rotation_degrees, rand_range(-20.0, 20.0), 0.4, Tween.TRANS_BACK, Tween.EASE_OUT)
	tween.start()

func _on_start_simulate():
	return

func _on_stop_simulate():
	alreadyStunn = false
	host.get_node("Sprite").z_index = 0
	host.get_node("Sprite").rotation_degrees = 0.0
	host.get_node("Sprite").position = Vector2.ZERO
	host.get_node("shadowSprite").modulate.a = 0.5
