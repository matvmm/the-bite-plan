# -- human.gd -- #
extends KinematicBody2D

var base_texture: Texture

onready var sprite = $Sprite


func _ready():
	add_to_group("human")
	base_texture = sprite.texture
