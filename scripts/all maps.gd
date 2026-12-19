# -- all maps.gd -- #
extends Node2D


func take_random_map(with_unpack: bool = true):
	var available_maps = []
	
	for i in get_children():
		i.hide()
		if i.name.begins_with("map " + str(Global.day) + " " + "1"):
			available_maps.append(i)
	
	if available_maps.size() == 0:
		print("no maps found for day ",  Global.day)
		print("take 99 day map")
		available_maps.append(get_node("map end"))
	
	randomize()
	var random_index = randi() % available_maps.size()
	if with_unpack: unpack_map(available_maps[random_index])
	return available_maps[random_index]

func unpack_map(map: Node2D):
	remove_child(map)
	get_tree().current_scene.add_child(map)
	map.global_position = Vector2.ZERO
	map.show()
	map.name = "map"
	
	var canvasModulate = get_tree().current_scene.get_node_or_null("CanvasModulate")
	if canvasModulate && "modulate_color" in map:
		canvasModulate.color = map.modulate_color
	
#	var ysort: YSort = map.get_node_or_null("YSort")
#	if ysort:
#		map.remove_child(ysort)
#		get_tree().current_scene.add_child(ysort)
#		ysort.global_position = Vector2.ZERO
	
	queue_free()
