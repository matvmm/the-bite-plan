extends CanvasLayer

onready var all_control = $all
onready var startButton = $all/right/vbox/startButton
onready var shadow_texturerect = $shadow
onready var shader_colorrect = $shader
onready var quota_label = $all/top/quotaLabel
onready var hvs_texturerect = $hvs
onready var remove_plan_points_button = $all/right/vbox/removePlanPointsButton
onready var tween = $Tween


func _ready():
	connect("updateSettings", self, "_on_update_settings")
	startButton.connect("pressed", self, "_on_start_button_pressed")
	remove_plan_points_button.connect("pressed", self, "_on_remove_plan_points_button_pressed")
	Global.connect("zombieSelected", self, "_on_zombie_selected")
	Global.connect("zombieUnselected", self, "_on_zombie_unselected")
#	quota_label.bbcode_text = Global.quotaTR["human"] % Global.quota["human"]
	
	show()
	hvs_texturerect.modulate.a = 0.0
	shadow_texturerect.show()
	_on_update_settings()
	hvs_texturerect.show()

func _on_update_settings():
	shader_colorrect.visible = true if Global.settings["show_crt_shader"] else false

func _on_start_button_pressed():
	Global.simulating = not Global.simulating
	if Global.simulating:
		Global.emit_signal("startSimulate")
		Global.simulating = true
#		startButton.text = "STOP"
		startButton.icon = load("res://sprites/buttons/stop_button1.png")
		tween.interpolate_property(all_control, "modulate:a", all_control.modulate.a, 0.4, 0.2)
		tween.interpolate_property(hvs_texturerect, "modulate:a", hvs_texturerect.modulate.a, 0.05, 0.2)
		tween.start()
	else:
		Global.emit_signal("stopSimulate")
		Global.simulating = false
#		startButton.text = "START"
		startButton.icon = load("res://sprites/buttons/start_button1.png")
		tween.interpolate_property(all_control, "modulate:a", all_control.modulate.a, 1.0, 0.2)
		tween.interpolate_property(hvs_texturerect, "modulate:a", hvs_texturerect.modulate.a, 0.00, 0.2)
		tween.start()

func _on_stop_button_pressed():
	Global.emit_signal("stopSimulate")
	Global.simulating = false

func _on_remove_plan_points_button_pressed():
	for i in get_tree().get_nodes_in_group("zombie"):
		if "selected" in i:
			if i.selected:
				i.remove_all_targets()
				break

func _on_zombie_selected():
	remove_plan_points_button.show()

func _on_zombie_unselected():
	var any_selected = false
	for i in get_tree().get_nodes_in_group("zombie"):
		if "selected" in i && i.selected:
			any_selected = true
			break
	
	if !any_selected:
		remove_plan_points_button.hide()
