# -- base_zombie.gd -- #
extends KinematicBody2D

export(String) var planPointScenePath = "res://scenes/plan_point.tscn"

var selected: bool = false
var touch_start_pos: Vector2 = Vector2.ZERO
var is_touching: bool = false
var mouse_start_pos: Vector2 = Vector2.ZERO
var is_mouse_pressing: bool = false

var base_texture: Texture

onready var sprite = $Sprite
onready var shadow_sprite = $shadowSprite

onready var plan_points: Node2D = get_tree().current_scene.get_node_or_null("plan_points")
onready var movementModule: Node2D = get_node_or_null("movementModule")


func _init():
	add_to_group("zombie")

func _ready():
	base_texture = sprite.texture

func _unhandled_input(event):
	if Global.simulating: return
	
	var is_click: bool = false
	var click_pos: Vector2 = Vector2.ZERO
	
	if Global.get_os() == "mobile":
		if event is InputEventScreenTouch:
			if event.pressed:
				touch_start_pos = event.position
				is_touching = true
				return
			else:
				if is_touching and event.position.distance_to(touch_start_pos) < 16.0:
					is_click = true
					click_pos = get_canvas_transform().affine_inverse().xform(event.position)
				is_touching = false
	else:
		if event is InputEventMouseButton and event.is_action("SET_POINT"):
			if event.pressed:
				mouse_start_pos = event.position
				is_mouse_pressing = true
				return
			else:
				if is_mouse_pressing and event.position.distance_to(mouse_start_pos) < 16.0:
					is_click = true
					click_pos = get_global_mouse_position()
				is_mouse_pressing = false
	
	if !is_click: return
	
	if sprite.get_rect().has_point(sprite.to_local(click_pos)):
		get_tree().set_input_as_handled()
		if selected:
			unselect()
		else:
			select()
		return
	
	if selected:
		for i in get_world_2d().direct_space_state.intersect_point(click_pos):
			if i.collider.is_in_group("zombie"): return
		
		for i in get_tree().get_nodes_in_group("plan point"):
			var local_pos = i.to_local(click_pos)
			if i.get_rect().has_point(local_pos):
				if remove_target(i.global_position): 
					get_tree().set_input_as_handled()
					return
		
		add_target(click_pos)
		get_tree().set_input_as_handled()

func add_target(new_target: Vector2):
	movementModule.target_queue.append(new_target)
	
	if plan_points:
		var plan_point: Sprite = load(planPointScenePath).instance()
		plan_points.add_child(plan_point)
		var linearray: Array = movementModule.target_queue.duplicate()
		linearray.insert(0, movementModule.start_position)
		plan_points.update_line(get_instance_id(), linearray)
		plan_point.create_point(new_target, get_instance_id(), movementModule.target_queue.size())
	
	print("Added new target point: " + str(new_target))

func remove_target(target: Vector2):
	movementModule.target_queue.erase(target)
	var s: bool = false
	for i in get_tree().get_nodes_in_group("plan point"):
		if i.global_position == target:
			if i.get_meta("zombie_id") == get_instance_id():
				i.remove_point()
				s = true
#	if plan_points && plan_points.line: pan_points.line.points.erase(target)
	if plan_points:
		if movementModule.target_queue.size() > 0:
			var linearray: Array = movementModule.target_queue.duplicate()
			linearray.insert(0, movementModule.start_position)
			plan_points.update_line(get_instance_id(), linearray)
		else:
			plan_points.remove_line(get_instance_id())
		plan_points.renumber(get_instance_id())
	
	print("Removed target point: " + str(target))
	return s

func remove_all_targets():
	movementModule.target_queue.clear()
	
	for i in get_tree().get_nodes_in_group("plan point"):
		if i.get_meta("zombie_id") == get_instance_id():
			i.remove_point()
#			i.queue_free()
	
	if plan_points:
		plan_points.remove_line(get_instance_id())
	
	print("Removed all target points")

func select():
	selected = true
	Global.emit_signal("zombieSelected")
	if plan_points: plan_points.enable_select_mode(get_instance_id())
	sprite.modulate.b = 0.5
	shadow_sprite.modulate = Color(0.5, 0.5, 0.25, 1.0)
	for i in get_tree().get_nodes_in_group("zombie"):
		if i != self && i.has_method("unselect"): i.unselect()

func unselect():
	selected = false
	Global.emit_signal("zombieUnselected")
	if plan_points: plan_points.disable_select_mode(get_instance_id())
	sprite.modulate.b = 1.0
	shadow_sprite.modulate = Color(0.0, 0.0, 0.0, 1.0)
#	if target_queue.size() > 0: remove_target(target_queue[target_queue.size()-1])
