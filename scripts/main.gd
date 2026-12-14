# -- main.gd --
extends Node2D

var currentQuotaIndex: int

onready var canvas_layer = $CanvasLayer
onready var quota_label = $CanvasLayer/all/top/quotaLabel
onready var quota_completed_label = $CanvasLayer/all/top/quotaCompletedLabel
onready var tween_canvas_layer = $CanvasLayer/Tween
onready var next_day_button = $CanvasLayer/all/right/vbox/nextDay


func _ready():
	Global.connect("updateQuotaStats", self, "update_quota_text")
	next_day_button.connect("pressed", self, "_on_next_day_button_pressed")
	
	take_map()
	update_quota_text()
	
	next_day_button.hide()
	
	Global.fade_screen(1.0, 0.0)

func take_map():
	var allmaps: Node2D = load("res://scenes/all maps.tscn").instance()
	add_child(allmaps)
	allmaps.take_random_map(true)
	if get_node_or_null("map"):
		if get_node("map").get_node_or_null("quota"):
			currentQuotaIndex = get_node("map").get_node("quota").quotaIndex

func update_quota_text():
	var current = Global.get_current_quota_states()
	var lines = PoolStringArray()
	for i in Global.quotaList[currentQuotaIndex]:
		if Global.quotaTR.has(i) && current.has(i):
			lines.append("[color=yellow]" if Global.check_quota_option_done(currentQuotaIndex, i) else "[color=white]")
			lines.append(Global.quotaTR[i] % [current[i], Global.quotaList[currentQuotaIndex][i]])
	# quota_label.bbcode_text = "DAY "+str(Global.day)+"\n" + "".join(lines) + "\n" if lines.size() > 0 else ""
	quota_label.bbcode_text = "DAY "+str(Global.day)
	for i in lines:
		quota_label.bbcode_text += ("\n" if lines.find(i) < lines.size()-1 else "")+str(i)
	
	
	if Global.check_quota_done(currentQuotaIndex):
		next_day_button.show()
		tween_canvas_layer.interpolate_property(next_day_button, "modulate:a", 0.0, 1.0, 0.3)
		tween_canvas_layer.interpolate_property(quota_completed_label, "modulate:a", quota_completed_label.modulate.a, 1.0, 0.3)
		tween_canvas_layer.start()
		Global.emit_signal("completed")
	else:
		next_day_button.hide()
		tween_canvas_layer.interpolate_property(quota_completed_label, "modulate:a", quota_completed_label.modulate.a, 0.0, 0.2)
		tween_canvas_layer.start()

func _on_next_day_button_pressed():
	Global.next_day()
