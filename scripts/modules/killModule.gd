# -- killModule.gd -- #
# |- Area2D
# |- |- CollisionShape2D
extends Node2D

export(String) var killTo = "human"

onready var area = $Area2D
onready var collision_shape = $Area2D/CollisionShape2D
onready var host: Node2D = get_parent()


func _ready():
	area.connect("body_entered", self, "_on_body_entered")

func _on_body_entered(body: Node2D):
	if !Global.simulating: return
	
	if body.is_in_group("human") && body != host:
		if body.has_node("movementModule"): if body.get_node("movementModule").infected: return
		
		if body.has_node("Sprite"): body.get_node("Sprite").texture = preload("res://sprites/zombies/zombie_1.png")
		if body.has_node("movementModule"):
			body.get_node("movementModule").speed *= 0.5
			body.get_node("movementModule").acceleration *= 0.75
			body.get_node("movementModule").infected = true
			body.get_node("movementModule").start_movement()
		if body.has_node("reactionArea"):
			body.get_node("reactionArea").reacting = false
		
		Global.infected += 1
		Global.emit_signal("updateQuotaStats")
