# -- human.gd -- #
extends KinematicBody2D

onready var sprite = $Sprite


func _ready():
	add_to_group("human")
