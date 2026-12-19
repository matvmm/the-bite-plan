# -- main.gd --
extends Node2D

var currentQuotaIndex: int
var currentSpeedGame: int = 0

onready var canvas_layer = $CanvasLayer
onready var quota_label = $CanvasLayer/all/top/quotaLabel
onready var quota_completed_label = $CanvasLayer/all/top/quotaCompletedLabel
onready var tween_canvas_layer = $CanvasLayer/Tween
onready var next_day_button = $CanvasLayer/all/right/vbox/nextDay
onready var speed_button = $CanvasLayer/all/bottom/speedButton


func _ready():
	Global.connect("updateQuotaStats", self, "update_quota_text")
	Global.connect("startSimulate", self, "_on_start_simulate")
	Global.connect("stopSimulate", self, "_on_stop_simulate")
	next_day_button.connect("pressed", self, "_on_next_day_button_pressed")
	speed_button.connect("pressed", self, "_on_speed_button_pressed")
	
	take_map()
	update_quota_text()
	_on_speed_button_pressed()
	
	next_day_button.hide()
	
	Global.fade_screen(1.0, 0.0)

func take_map():
	var allmaps: Node2D = load("res://scenes/all maps.tscn").instance()
	add_child(allmaps)
	allmaps.take_random_map(true)
	if get_node_or_null("map"):
		if get_node("map").get_node_or_null("quota"):
			if get_node("map").get_node("quota").quotaIndex == -1:
				currentQuotaIndex = -1
				quota_label.hide()
				return
			currentQuotaIndex = get_node("map").get_node("quota").quotaIndex

func update_quota_text():
	if currentQuotaIndex == -1: return
	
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

func _on_speed_button_pressed():
	currentSpeedGame += 1
	if currentSpeedGame > 2: currentSpeedGame = 0
	
	match currentSpeedGame:
		0:
			Engine.time_scale = 0.5
			speed_button.icon = load("res://sprites/buttons/speed_05_button1.png")
		1:
			Engine.time_scale = 1.0
			speed_button.icon = load("res://sprites/buttons/speed_1_button1.png")
		2:
			Engine.time_scale = 2.0
			speed_button.icon = load("res://sprites/buttons/speed_2_button1.png")

func _on_start_simulate():
	speed_button.show()

func _on_stop_simulate():
	speed_button.hide()
