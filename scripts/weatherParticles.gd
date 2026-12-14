extends Node2D

func _ready():
	var allweathers: Array = []
	for i in get_children():
		i.hide()
		allweathers.append(i)
		allweathers.append(self)
	
	randomize()
	allweathers[randi() % allweathers.size()].show()
