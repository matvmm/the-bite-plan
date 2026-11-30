# -- movementModule.gd -- #
extends Node2D

export(float) var speed = 75.0
export(float) var acceleration = 5.0

export(bool) var startTargetMovementOnStartSimulating = false

var vel: Vector2 = Vector2.ZERO
var target_position: Vector2 = Vector2.ZERO
var current_queue_num: int = 0
var start_position: Vector2 = Vector2.ZERO
var target_queue: Array = []
var has_target: bool = false

onready var host: Node2D = get_parent()

signal endTurn


func _ready():
	start_position = host.global_position
	if startTargetMovementOnStartSimulating: Global.connect("startSimulate", self, "start_movement")
	Global.connect("stopSimulate", self, "reset_movement")

func _physics_process(delta):
	if !has_target || target_queue.size() == 0: return
	
	if target_queue.size()-1 >= current_queue_num:
		target_position = target_queue[current_queue_num]
	else:
		print("I finished :) .")
		emit_signal("endTurn")
#		reset_movement()
		return
	
	var dir: Vector2 = (target_position - global_position).normalized()
	vel = vel.linear_interpolate(dir * speed, acceleration * delta)
	
	var vel: Vector2 = host.move_and_slide(vel)
	
	host.sprite.flip_h = true if vel.x < 0.0 else false
	
	if host.is_on_wall():
		has_target = false
		print("Zombie " + self.name + "says: 'I DONT KNOW HOW TO WALK AROUND THE WALL!!!!!!! >:('.")
		return
	
	# position = position.move_toward(target_position, speed * delta)
	
	if host.global_position.distance_to(target_position) < 2.0:
		current_queue_num += 1
		# has_target = false

func reset_movement():
	has_target = false
	current_queue_num = 0
	vel = Vector2.ZERO
	host.global_position = start_position

func reset_target_queue():
	has_target = false
	target_queue.clear()
	if get_tree().get_nodes_in_group("plan point").size() > 0:
		for i in get_tree().get_nodes_in_group("plan point"):
			i.queue_free()
	if host.plan_points: host.plan_points.remove_line(host.get_instance_id())
	current_queue_num = 0
	vel = Vector2.ZERO
	global_position = start_position

func start_movement():
	if !target_queue.size() > 0: return
	if host.has_method("unselect"): host.unselect()
	has_target = true
