# -- shotgunModule.gd -- #
# |- Sprite
# |- Area2D
# |- |- CollisionShape2D
# |- Timer
extends Node2D

export(String) var shootTo = "zombie"
export(float) var reloadTime = 1.0
export(PackedScene) var bloodVisualScene = load("res://scenes/bloodVisual.tscn")
export(Array) var shotgunSounds = [
	preload("res://sounds/shotgun1.mp3"),
	preload("res://sounds/shotgun_reloaded1.mp3")
]

var canShoot: bool = true
var start_shootTo: String

onready var host: Node2D = get_parent()
onready var sprite = $Sprite
onready var area = $Area2D
onready var collision_shape = $Area2D/CollisionShape2D
onready var timer = $Timer
onready var tween = $Tween
onready var cpu_particles_2d = $CPUParticles2D
onready var sound = $sound


func _ready():
	timer.wait_time = reloadTime
	start_shootTo = shootTo
	
	area.connect("body_entered", self, "_on_body_entered")
	timer.connect("timeout", self, "_on_timeout")
	Global.connect("startSimulate", self, "_on_start_simulate")
	Global.connect("stopSimulate", self, "_on_stop_simulate")

func _draw():
	if !Global.settings["show_zones"]: return
	
	draw_circle(to_local(collision_shape.global_position), collision_shape.shape.radius, Color(1.0, 1.0, 1.0, 0.25 if !Global.simulating else 0.1))

func _on_body_entered(body: Node2D):
	if !Global.simulating || !canShoot: return
	
	if body.is_in_group(shootTo):
		shoot(body)

func _on_timeout():
	canShoot = true
	tween.interpolate_property(sprite, "rotation_degrees", sprite.rotation_degrees, 0.0, 0.3, Tween.TRANS_BACK, Tween.EASE_OUT)
	tween.interpolate_property(sprite, "position:x", sprite.position.x, 0.0, 0.3, Tween.TRANS_CIRC, Tween.EASE_OUT)
	sprite.flip_h = false
	tween.start()
	
	sound.volume_db = Global.settings["sound_volume"]-5.0
	sound.stream = shotgunSounds[1]
	sound.play()
	
	if area.get_overlapping_bodies().size() > 0:
		for i in area.get_overlapping_bodies():
			_on_body_entered(i)

func shoot(body: Node2D):
	if !Global.simulating || !canShoot: return
	if body.has_node("movementModule"): if body.get_node("movementModule").shooted == true: return
	
	if body.has_node("Sprite"):
#		body.get_node("Sprite").rotation_degrees = 90.0
		tween.interpolate_property(body.get_node("Sprite"), "rotation_degrees", body.get_node("Sprite").rotation_degrees, 90.0, 0.5, Tween.TRANS_BOUNCE, Tween.EASE_OUT)
	if body.has_node("movementModule"):
		body.get_node("movementModule").shooted = true
		body.get_node("movementModule").stop_movement()
		body.get_node("movementModule").stop_run_animation()
	if body.has_node("killModule"):
		body.get_node("killModule").canKill = false
	if host.has_node("messageModule"):
		var allSays: Array = [
			"Not today.", "Stay down!",
			"I SAID STAY BACK!!!",
			"One less.", "Wrong door, buddy!",
			"Just another Monday.", "Really?"
		]
		host.get_node("messageModule").stop_next_say()
		host.get_node("messageModule").say(allSays[randi()%allSays.size()], 1.00)
	
	var bloodVisual: Node2D = bloodVisualScene.instance()
	if body.is_in_group("zombie"): bloodVisual.color = Color.green
	get_tree().current_scene.add_child(bloodVisual)
	bloodVisual.global_position = body.global_position
	
	sound.volume_db = Global.settings["sound_volume"]-5.0
	sound.stream = shotgunSounds[0]
	sound.play()
	
	sprite.show()
	if "global_position" in body:
		sprite.flip_h = true if host.global_position > body.global_position else false
		sprite.position.x = 0.0 if host.global_position > body.global_position else -8.0
	
	var sprposx: float = sprite.position.x
	tween.interpolate_property(sprite, "position:x", -10.0, sprposx, 0.4, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.interpolate_property(sprite, "rotation_degrees", sprite.rotation_degrees, 45.0, 0.6, Tween.TRANS_BACK, Tween.EASE_OUT)
	tween.start()
	get_tree().current_scene.get_node("Camera2D").shake(4.0, 0.3)
	cpu_particles_2d.restart()
	
	canShoot = false
	timer.start()

func _process(delta):
	update()

func _on_stop_simulate():
	canShoot = true
	shootTo = start_shootTo
	_on_timeout()
	update()
	timer.stop()

func _on_start_simulate():
	update()
