# -- human.gd -- #
extends KinematicBody2D

var base_texture: Texture

onready var sprite = $Sprite


func _init():
	add_to_group("human")

func _ready():
	sprite.texture = load("res://sprites/humans/human_wb_" + str(1+randi()%6) + ".png")
	base_texture = sprite.texture
