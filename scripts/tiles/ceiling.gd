extends Node2D

export(NodePath) var anotherSpritesPath

var alreadyVisible: bool = false

onready var sprite = $TextureRect
onready var anotherSprites = get_node_or_null(anotherSpritesPath)
onready var area = $Area2D
onready var collision_shape = $Area2D/CollisionShape2D
onready var tween = $Tween


func _ready():
	show()
	anotherSprites.modulate.a = 1.0
	
	area.connect("body_entered", self, "_on_body_entered")
	area.connect("body_exited", self, "_on_body_exited")
	Global.connect("startSimulate", self, "_on_start_simulate")
	
	yield(get_tree().create_timer(0.25), "timeout")
	call_deferred("_on_start_simulate")

func _on_body_entered(body: Node2D):
	if !Global.simulating || alreadyVisible: return
	
	if body.is_in_group("zombie"):
		tween.interpolate_property(sprite, "modulate:a", sprite.modulate.a, 0.0, 0.15)
		tween.interpolate_property(anotherSprites, "modulate:a", anotherSprites.modulate.a, 0.5, 0.15)
		tween.start()
		alreadyVisible = true

func _on_start_simulate():
	var zombie_inside = false
	for i in area.get_overlapping_bodies():
		if i.is_in_group("zombie"):
			zombie_inside = true
			break
	
	if zombie_inside:
		tween.interpolate_property(sprite, "modulate:a", sprite.modulate.a, 0.0, 0.15)
		tween.interpolate_property(anotherSprites, "modulate:a", anotherSprites.modulate.a, 0.5, 0.15)
		tween.start()
		alreadyVisible = true
	else:
		tween.interpolate_property(sprite, "modulate:a", sprite.modulate.a, 1.0, 0.15)
		tween.interpolate_property(anotherSprites, "modulate:a", anotherSprites.modulate.a, 1.0, 0.15)
		tween.start()
		alreadyVisible = false
