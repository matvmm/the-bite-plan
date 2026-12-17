extends Node2D

export(String) var killTo = "human"
export(PackedScene) var killModuleScene = load("res://scenes/modules/killModule.tscn")
export(PackedScene) var bloodVisualScene = load("res://scenes/bloodVisual.tscn")
export(Array) var killSounds = [
	preload("res://sounds/zombie_kill1.mp3"),
	preload("res://sounds/zombie_kill2.mp3"),
	preload("res://sounds/zombie_kill3.mp3")
]

var canKill: bool = true
var exceptions: Array = []

onready var area = $Area2D
onready var collision_shape = $Area2D/CollisionShape2D
onready var host: Node2D = get_parent()
onready var sound = $sound


func _ready():
	area.connect("body_entered", self, "_on_body_entered")
	Global.connect("stopSimulate", self, "_on_stop_simulate")

func _draw():
	if !Global.settings["show_zones"]: return
	
	draw_circle(to_local(collision_shape.global_position), collision_shape.shape.radius, Color(1.0, 0.5, 0.5, 0.25 if !Global.simulating else 0.1))

func _on_body_entered(body: Node2D):
	if !Global.simulating || !canKill: return
	
	for i in exceptions: if body.get_instance_id() == i: return
	if body.is_in_group(killTo) && body != host:
		if body.has_node("movementModule"): if body.get_node("movementModule").infected: return
		
		if body.has_node("Sprite"): 
			body.get_node("Sprite").texture = preload("res://sprites/zombies/zombie_wb_1.png")
		if body.has_node("reactionArea"):
			body.get_node("reactionArea")._stop_simulate()
		if body.has_node("movementModule"):
			body.get_node("movementModule").speed *= 0.5
			body.get_node("movementModule").acceleration *= 0.75
			body.get_node("movementModule").infect()
			body.get_node("movementModule").start_movement()
		if body.has_node("shotgunModule"):
			body.get_node("shotgunModule").shootTo = "human"
		if body.has_node("messageModule"):
			body.get_node("messageModule").stop_next_say()
			body.get_node("messageModule").say("[color=red][shake]AAAAaaaa-a-a...", 0.75)
		if !body.has_node("killModule"):
			var killModule: Node2D = killModuleScene.instance()
			body.add_child(killModule)
			killModule.exceptions.append(host.get_instance_id())
		
		var bloodVisual: Node2D = bloodVisualScene.instance()
		get_tree().current_scene.add_child(bloodVisual)
		bloodVisual.global_position = body.global_position
		
		get_tree().get_first_node_in_group("camera").shake()
		
		sound.stream = killSounds[randi() % killSounds.size()]
		sound.volume_db = Global.settings["sound_volume"]+4.0
		sound.play()
		
		body.collision_layer = 4   # = 3 layer
		if body.is_in_group("human"): body.remove_from_group("human")
		body.add_to_group("zombie")
		
		Global.infected += 1
		Global.emit_signal("updateQuotaStats")

func _on_stop_simulate():
	canKill = true

func _process(delta):
	update()
