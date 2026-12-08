# -- reactionArea.gd -- #
# |- Area2D
# |- |- CollisionShape2D
# |- Node2D (visual target position) (optional)
# |- |- Node2D (1 target)
# |- |- Node2D (2 target)
# |- |- ... (3-99 target)
extends Node2D

export(String) var reactTo = "zombie"
export(Array) var reactTargetQueue = []
export(NodePath) var targetPositionVisualPath

var reacting: bool = true

onready var area = $Area2D
onready var collision_shape = $Area2D/CollisionShape2D
onready var host: Node2D = get_parent()
onready var targetPositionVisual: Node2D = get_node_or_null(targetPositionVisualPath)
onready var movementModule: Node2D = get_node_or_null("../movementModule")
onready var raycast = $RayCast2D
onready var timer = $Timer


func _ready():
	reactTargetQueue.append(host.global_position)
	if targetPositionVisual:
		for i in targetPositionVisual.get_children():
			reactTargetQueue.append(i.global_position)
			i.queue_free()
	
	timer.connect("timeout", self, "_on_timer_timeout")
	movementModule.target_queue = reactTargetQueue.duplicate()
	Global.connect("stopSimulate", self, "_host_end_turn")
	Global.connect("startSimulate", self, "_on_start_simulate")
	if movementModule.has_signal("endTurn"): movementModule.connect("endTurn", self, "_host_end_turn")
	area.connect("body_entered", self, "_on_body_entered")

func _on_timer_timeout():
	if !reacting: return
	
	if area.get_overlapping_bodies().size() > 0:
		for i in area.get_overlapping_bodies():
			_on_body_entered(i)

func _on_body_entered(body: Node2D):
	if !reacting || !Global.simulating: return
	
	if body.is_in_group(reactTo) && host != body:
		if !check_visibility(body): return
		
		if movementModule.has_method("start_movement"):
			if movementModule:
				movementModule.start_movement()
			reacting = false

func check_visibility(body: Node2D):
	raycast.cast_to = raycast.to_local(body.global_position)
	raycast.force_raycast_update()
	if raycast.is_colliding():
		return raycast.get_collider() == body
	
	return false

func _on_start_simulate():
	timer.start()
	reacting = true

func _host_end_turn():
	timer.stop()
	reacting = false
