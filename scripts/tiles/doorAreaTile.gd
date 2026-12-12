# -- doorAreaTile.gd -- #
# |- CollisionShape2D
extends Area2D

export(NodePath) var doorSpritePath
export(Texture) var closeDoorTexture = preload("res://sprites/tiles/home elements/wall_door1.png")
export(Texture) var openDoorTexture = preload("res://sprites/tiles/home elements/wall_door2.png")

onready var collision_shape = $CollisionShape2D
onready var doorSprite = get_node_or_null(doorSpritePath)


func _ready():
	connect("body_entered", self, "_on_body_entered")
	connect("body_exited", self, "_on_body_exited")
	Global.connect("stopSimulate", self, "_on_stop_simulate")

func _on_body_entered(body: Node2D):
	if !Global.simulating || !doorSprite: return
	
	if body.is_in_group("human") || body.is_in_group("zombie"):
		if doorSprite.texture == closeDoorTexture:
			doorSprite.texture = openDoorTexture
			get_tree().get_first_node_in_group("camera").shake(1.0, 0.1)

func _on_stop_simulate():
	if !doorSprite: return
	
	doorSprite.texture = closeDoorTexture
