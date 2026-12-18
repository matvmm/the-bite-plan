# -- movementModule.gd -- #
# |- Tween
extends Node2D

export(float) var speed = 75.0
export(float) var acceleration = 5.0
export(bool) var infected = false
export(bool) var enableAnimations = true

export(bool) var startTargetMovementOnStartSimulating = false

var vel: Vector2 = Vector2.ZERO
var target_position: Vector2 = Vector2.ZERO
var current_queue_num: int = 0
var start_position: Vector2 = Vector2.ZERO
var target_queue: Array = []
var has_target: bool = false
var step_dir: int = 1
var endTurn_emited: bool = false
var isZombie: bool = false
var shooted: bool = false

var base_speed: float
var base_acceleration: float
var start_infected: bool

onready var host: Node2D = get_parent()
onready var tween: Tween = $Tween
onready var tweenForStaticAnimation: Tween
onready var tweenForRun: Tween
onready var dust_particles = $dustParticles
onready var sound = $sound

signal endTurn
signal wasInfected


func _ready():
	if host.has_node("Sprite"): host.get_node("Sprite").flip_h = randi() % 2 == 0
	base_speed = speed
	base_acceleration = acceleration
	start_infected = infected
	start_position = host.global_position
	isZombie = true if host.is_in_group("zombie") else false
	if startTargetMovementOnStartSimulating: Global.connect("startSimulate", self, "start_movement")
	Global.connect("stopSimulate", self, "reset_movement")
	if enableAnimations:
		var tweenForStaticAnimationI: Tween = Tween.new()
		add_child(tweenForStaticAnimationI)
		tweenForStaticAnimation = tweenForStaticAnimationI
		
		var tweenForRunI: Tween = Tween.new()
		add_child(tweenForRunI)
		tweenForRun = tweenForRunI
		
		start_static_animations()

func start_static_animations():
	if shooted: return
	
	var sprite = host.get_node("Sprite")
	tweenForStaticAnimation.interpolate_property(sprite, "scale", Vector2(0.95, 1.00), Vector2(1.00, 0.95), 0.75, Tween.TRANS_CIRC, Tween.EASE_IN_OUT)
	tweenForStaticAnimation.interpolate_property(sprite, "scale", Vector2(1.00, 0.95), Vector2(0.95, 1.00), 0.75, Tween.TRANS_CIRC, Tween.EASE_IN_OUT, 0.75)
	tweenForStaticAnimation.repeat = true
	tweenForStaticAnimation.start()

func start_run_animation():
	if !enableAnimations || shooted: return
	
	var sprite = host.get_node("Sprite")
	var shadowSprite = host.get_node("shadowSprite")
	tweenForStaticAnimation.stop_all()
	tweenForRun.stop_all()
	
	var phase_duration = 0.35 - (speed / base_speed) * 0.2
	phase_duration = clamp(phase_duration, 0.12, 0.35)
	
	tweenForRun.interpolate_property(sprite, "position", Vector2(0, 0), Vector2(0, -3), phase_duration, Tween.TRANS_SINE, Tween.EASE_OUT)
	tweenForRun.interpolate_property(sprite, "rotation", -0.1, 0.1, phase_duration, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	tweenForRun.interpolate_property(shadowSprite, "scale", Vector2.ONE, Vector2.ONE*0.8, phase_duration, Tween.TRANS_SINE, Tween.EASE_OUT)
	
	tweenForRun.interpolate_property(sprite, "position", Vector2(0, -3), Vector2(0, 0), phase_duration, Tween.TRANS_SINE, Tween.EASE_IN, phase_duration)
	tweenForRun.interpolate_property(sprite, "rotation", 0.1, -0.1, phase_duration, Tween.TRANS_SINE, Tween.EASE_IN_OUT, phase_duration)
	tweenForRun.interpolate_property(shadowSprite, "scale", Vector2.ONE*0.8, Vector2.ONE, phase_duration, Tween.TRANS_SINE, Tween.EASE_IN, phase_duration)
	
	sound.volume_db = Global.settings["sound_volume"]+1.0
	sound.pitch_scale = phase_duration*7
	sound.play()
	
	tweenForRun.repeat = true
	tweenForRun.start()
	dust_particles.emitting = true

func stop_run_animation():
	if !enableAnimations: return
	
	var sprite = host.get_node("Sprite")
	var shadowSprite = host.get_node("shadowSprite")
	tweenForRun.stop_all()
	sprite.position = Vector2.ZERO
	sprite.rotation = 0.0
	shadowSprite.scale = Vector2.ONE
	sound.stop()
	tweenForStaticAnimation.start()
	dust_particles.emitting = false

func _physics_process(delta):
	if !has_target || target_queue.size() == 0 || !Global.simulating || shooted: return
	
	if target_queue.size()-1 >= current_queue_num:
		target_position = target_queue[current_queue_num]
	else:
		if infected:
			step_dir = -1
			current_queue_num = target_queue.size() - 1
		else:
			if !endTurn_emited:
				emit_signal("endTurn")
				endTurn_emited = true
				print("endTurn emited")
#		return
	
	if current_queue_num < 0 || current_queue_num >= target_queue.size(): return
	
	var dir: Vector2 = (target_position - global_position).normalized()
	vel = vel.linear_interpolate(dir * speed, acceleration * delta)
	
	vel = host.move_and_slide(vel)
	
	host.sprite.flip_h = true if vel.x < 0.0 else false
	
	if host.is_on_wall():
		has_target = false
		print("Zombie " + self.name + "says: 'I DONT KNOW HOW TO WALK AROUND THE WALL!!!!!!! >:('.")
		return
	
	# position = position.move_toward(target_position, speed * delta)
	
	if host.global_position.distance_to(target_position) < 2.0:
		current_queue_num += step_dir
		if infected && current_queue_num < 0:
			step_dir = 1
			current_queue_num = 0
		
		if !infected && current_queue_num >= target_queue.size():
			stop_run_animation()
			has_target = false
			if !endTurn_emited:
				endTurn_emited = true
				emit_signal("endTurn")

func reset_movement():
	has_target = false
	current_queue_num = 0
	step_dir = 1
	vel = Vector2.ZERO
	host.global_position = start_position
	host.show()
	shooted = false
	if host.has_node("Sprite"): host.get_node("Sprite").rotation_degrees = 0.0
	uninfect()
	if enableAnimations: stop_run_animation()
	if "base_texture" in host: host.sprite.texture = host.base_texture
	if host.get_node_or_null("reactionArea"): host.get_node_or_null("reactionArea").reacting = true

func reset_target_queue():
	has_target = false
	target_queue.clear()
	for i in get_tree().get_nodes_in_group("plan point"):
		if i.get_meta("zombie_id") == host.get_instance_id():
			i.queue_free()
	if host.plan_points: host.plan_points.remove_line(host.get_instance_id())
	current_queue_num = 0
	vel = Vector2.ZERO
	host.global_position = start_position
	if enableAnimations: stop_run_animation()

func start_movement():
	if !target_queue.size() > 0 || !Global.simulating: return
	if host.has_method("unselect"): host.unselect()
	has_target = true
	current_queue_num = 0
	endTurn_emited = false
	start_run_animation()

func stop_movement():
	if !Global.simulating: return
	has_target = false
	vel = Vector2.ZERO
	stop_run_animation()

func infect():
	if isZombie: return
	
	infected = true
	emit_signal("wasInfected")

func uninfect():
	if isZombie: return
	
	speed = base_speed
	acceleration = base_acceleration
	infected = start_infected
	if host.is_in_group("zombie"): host.remove_from_group("zombie")
	if !host.is_in_group("cat"): host.add_to_group("human")
	host.collision_layer = 8   # = 4 layer
	if host.has_node("killModule"):
		host.get_node("killModule").queue_free()
