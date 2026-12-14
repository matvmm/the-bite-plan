# -- all maps.gd -- #
extends Node2D


func take_random_map(with_unpack: bool = true):
	var available_maps = []
	
	for child in get_children():
		if child.name.begins_with("map " + str(Global.day) + " "):
			available_maps.append(child)
	
	if available_maps.size() == 0:
		print("no maps found for day ",  Global.day)
		queue_free()
		return
	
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
	
#	var ysort: YSort = map.get_node_or_null("YSort")
#	if ysort:
#		map.remove_child(ysort)
#		get_tree().current_scene.add_child(ysort)
#		ysort.global_position = Vector2.ZERO
	
	queue_free()
