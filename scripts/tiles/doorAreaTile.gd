# -- doorAreaTile.gd -- #
# |- CollisionShape2D
extends Area2D

export(NodePath) var doorSpritePath
export(Texture) var closeDoorTexture = preload("res://sprites/tiles/home elements/wall_door1.png")
export(Texture) var openDoorTexture = preload("res://sprites/tiles/home elements/wall_door2.png")

onready var collision_shape = $CollisionShape2D
onready var doorSprite = get_node_or_null(doorSpritePath)
onready var sound: AudioStreamPlayer2D


func _ready():
	connect("body_entered", self, "_on_body_entered")
	connect("body_exited", self, "_on_body_exited")
	Global.connect("stopSimulate", self, "_on_stop_simulate")
	
	var soundI: AudioStreamPlayer2D = AudioStreamPlayer2D.new()
	soundI.stream = load("res://sounds/door_open1.mp3")
	add_child(soundI)
	sound = soundI

func _on_body_entered(body: Node2D):
	if !Global.simulating || !doorSprite: return
	
	if body.is_in_group("human") || body.is_in_group("zombie"):
		if doorSprite.texture == closeDoorTexture:
			doorSprite.texture = openDoorTexture
			get_tree().get_first_node_in_group("camera").shake(2.0, 0.2)
			sound.volume_db = Global.settings["sound_volume"]-1.0
			sound.play()

func _on_stop_simulate():
	if !doorSprite: return
	
	doorSprite.texture = closeDoorTexture
