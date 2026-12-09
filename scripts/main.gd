# -- main.gd --
extends Node2D

var currentQuotaIndex: int

onready var canvas_layer = $CanvasLayer
onready var quota_label = $CanvasLayer/all/top/quotaLabel
onready var quota_completed_label = $CanvasLayer/all/top/quotaCompletedLabel
onready var tween_canvas_layer = $CanvasLayer/Tween


func _ready():
	take_quota()
	update_quota_text()
	Global.connect("updateQuotaStats", self, "update_quota_text")

func take_quota(index: int = -1):
	if index == -1:
		randomize()
		index = randi() % Global.quotaList.size()
	currentQuotaIndex = index

func update_quota_text():
	var current = Global.get_current_quota_states()
	var lines = PoolStringArray()
	for i in Global.quotaList[currentQuotaIndex]:
		if Global.quotaTR.has(i) && current.has(i): lines.append(Global.quotaTR[i] % [current[i], Global.quotaList[currentQuotaIndex][i]])
	quota_label.text = ";\n".join(lines) + "." if lines.size() > 0 else ""
	
	if Global.check_quota_done(currentQuotaIndex):
		tween_canvas_layer.interpolate_property(quota_completed_label, "modulate:a", quota_completed_label.modulate.a, 1.0, 0.3)
		tween_canvas_layer.start()
	else:
		tween_canvas_layer.interpolate_property(quota_completed_label, "modulate:a", quota_completed_label.modulate.a, 0.0, 0.2)
		tween_canvas_layer.start()
