extends Node2D

onready var floor_sprite = $"floor sprite"


func _ready():
	if floor_sprite:
		randomize()
		floor_sprite.texture = load("res://sprites/tiles/floor/floor" + str(1+randi() % 5) + ".png")
