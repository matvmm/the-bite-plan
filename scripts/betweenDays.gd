extends Node2D

onready var day_label = $CanvasLayer/dayLabel
onready var stats_label = $CanvasLayer/statsLabel
onready var tween = $Tween


func _ready():
	var day_label_pos: Vector2 = day_label.rect_position
	day_label.modulate.a = 0.0
	day_label.rect_pivot_offset = day_label.rect_size/2
	day_label.text = "DAY " + str(Global.day-1)
	stats_label.modulate.a = 0.0
	stats_label.text = (
		"Level Time: " + str(Global.stats["timeS"])+"."+str(Global.stats["timeMS"])+"s" +"\n"+
		"Total Time: " + str(Global.stats["total_timeS"])+"."+str(Global.stats["total_timeMS"])+"s"
	)
	
	yield(get_tree().create_timer(0.25), "timeout")
	
	tween.interpolate_property(day_label, "modulate:a", 0.0, 1.0, 0.5)
	tween.interpolate_property(stats_label, "modulate:a", 0.0, 1.0, 0.5)
	tween.interpolate_property(day_label, "rect_position:y", day_label_pos.y-32.0, day_label_pos.y, 0.5, Tween.TRANS_CIRC, Tween.EASE_OUT)
	tween.start()
	
	yield(get_tree().create_timer(1.0), "timeout")
	
	day_label.text = "DAY " + str(Global.day)
	tween.interpolate_property(day_label, "rect_scale", Vector2.ONE*1.2, Vector2.ONE, 0.5, Tween.TRANS_BOUNCE, Tween.EASE_OUT)
	tween.start()
	
	yield(get_tree().create_timer(1.5), "timeout")
	
	tween.interpolate_property(day_label, "modulate:a", 1.0, 0.0, 0.5)
	tween.interpolate_property(stats_label, "modulate:a", 1.0, 0.0, 0.5)
	tween.interpolate_property(day_label, "rect_position:y", day_label_pos.y, day_label_pos.y+32.0, 0.5, Tween.TRANS_CIRC, Tween.EASE_IN)
	tween.start()
	
	yield(get_tree().create_timer(0.75), "timeout")
	
	get_tree().change_scene("res://scenes/main.tscn")
