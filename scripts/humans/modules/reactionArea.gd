# -- reactionArea.gd -- #
# |- Area2D
# |- |- CollisionShape2D
# |- Node2D (name: targetPositionVisual) (visual target position) (optional)
# |- |- Node2D (1 target)
# |- |- Node2D (2 target)
# |- |- ... (3-99 target)
extends Node2D

export(String) var reactTo = "zombie"
export(float) var timeToReact = 0.1
export(Array) var reactTargetQueue = []
export(NodePath) var targetPositionVisualPath

var reacting: bool = true
var currentStep: int = 1

onready var area = $Area2D
onready var collision_shape = $Area2D/CollisionShape2D
onready var host: Node2D = get_parent()
onready var targetPositionVisual: Node2D = get_node_or_null(targetPositionVisualPath)
onready var movementModule: Node2D = get_node_or_null("../movementModule")
onready var raycast = $RayCast2D
onready var timer = $Timer


func _ready():
	reactTargetQueue = reactTargetQueue.duplicate()
	reactTargetQueue.clear()
	reactTargetQueue.append(host.global_position)
	
	print("Host: ", host.name, " targetPositionVisual: ", targetPositionVisual)
	
	if targetPositionVisual == null: targetPositionVisual = get_node_or_null("targetPositionVisual")
	if targetPositionVisual:
		for i in targetPositionVisual.get_children():
			reactTargetQueue.append(i.global_position)
#			i.queue_free()
	
	print("Host: ", host.name, " targetPositionVisual: ", targetPositionVisual)
	print("Final queue for ", host.name, ": ", reactTargetQueue)
	
	timer.wait_time = timeToReact
	
	timer.connect("timeout", self, "_on_timer_timeout")
	Global.connect("stopSimulate", self, "_stop_simulate")
	Global.connect("startSimulate", self, "_on_start_simulate")
	movementModule.connect("endTurn", self, "_host_end_turn")
	movementModule.connect("wasInfected", self, "give_movement_module_full_queue")
	area.connect("body_entered", self, "_on_body_entered")

func _draw():
	if !Global.settings["show_zones"]: return
	
	draw_circle(to_local(collision_shape.global_position), collision_shape.shape.radius, Color(1.0, 1.0, 1.0, 0.25 if !Global.simulating else 0.1))

func _on_timer_timeout():
	if !reacting: return
	
	if area.get_overlapping_bodies().size() > 0:
		for i in area.get_overlapping_bodies():
			_on_body_entered(i)

func _on_body_entered(body: Node2D):
	if !reacting || !Global.simulating: return
	print("------- body: ", body.name, " groups: ", body.get_groups())
	
	if body.is_in_group(reactTo) && host != body:
		if !check_visibility(body): return
		
		if movementModule.has_method("start_movement"):
			if movementModule:
				if !movementModule.infected: next_target_step()
			reacting = false

func check_visibility(body: Node2D):
	raycast.cast_to = raycast.to_local(body.global_position)
	raycast.force_raycast_update()
	if raycast.is_colliding():
		return raycast.get_collider() == body
	
	return false

func next_target_step():
	if !movementModule || currentStep >= reactTargetQueue.size(): return
	
	print(host.name, " moving to: ", reactTargetQueue[currentStep])
	movementModule.target_queue = [reactTargetQueue[currentStep]]
	movementModule.start_movement()
	if host.has_node("messageModule"):
		var allSays: Array = [
			"Aw f*ck!", "Oh no..",
			"AAAAAA!!!", "Ah-a!..",
			"!!!", "ZOMBIE!", "O_O"
		]
		host.get_node("messageModule").stop_next_say()
		host.get_node("messageModule").say(allSays[randi()%allSays.size()], 1.00)
	
	currentStep += 1

func _host_end_turn():
	reacting = true
	timer.start()
	call_deferred("_on_timer_timeout")

func _on_start_simulate():
	print(host.name, " _on_start_simulate called")
	timer.start()
	reacting = true
	update()

func _stop_simulate():
	print(host.name, " _stop_simulate called")
	timer.stop()
	currentStep = 1
	reacting = false
	update()

func _process(delta):
	update()

func give_movement_module_full_queue():
	if movementModule:
		movementModule.target_queue = reactTargetQueue.duplicate()
		movementModule.start_movement()
