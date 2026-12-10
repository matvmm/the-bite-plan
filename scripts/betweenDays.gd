extends Node2D

onready var day_label = $CanvasLayer/dayLabel
onready var tween = $Tween


func _ready():
	var day_label_pos: Vector2 = day_label.rect_position
	day_label.modulate.a = 0.0
	day_label.text = "DAY " + str(Global.day)
	
	yield(get_tree().create_timer(0.25), "timeout")
	
	tween.interpolate_property(day_label, "modulate:a", 0.0, 1.0, 0.5)
	tween.interpolate_property(day_label, "rect_position:y", day_label_pos.y-32.0, day_label_pos.y, 0.5, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.start()
	
	yield(get_tree().create_timer(2.5), "timeout")
	
	tween.interpolate_property(day_label, "modulate:a", 1.0, 0.0, 0.5)
	tween.interpolate_property(day_label, "rect_position:y", day_label_pos.y, day_label_pos.y+32.0, 0.5, Tween.TRANS_CIRC, Tween.EASE_IN)
	tween.start()
	
	yield(get_tree().create_timer(0.75), "timeout")
	
	get_tree().change_scene("res://scenes/main.tscn")
