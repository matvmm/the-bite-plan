# -- human.gd -- #
extends KinematicBody2D

var base_texture: Texture

onready var sprite = $Sprite


func _init():
	add_to_group("human")

func _ready():
	base_texture = sprite.texture
