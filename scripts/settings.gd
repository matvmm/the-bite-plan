extends Control

onready var show_blood_checkbutton = $vbox/show_blood_checkbutton
onready var show_weather_checkbutton = $vbox/show_weather_checkbutton
onready var show_crt_shader_checkbutton = $vbox/show_crt_shader_checkbutton
onready var done_button = $vbox/done_button
onready var ver = $ver

signal done


func _ready():
	ver.text = Global.ver
	
#	show_blood_checkbutton.connect("pressed", self, "show_blood_checkbutton_pressed")
#	show_weather_checkbutton.connect("pressed", self, "show_weather_checkbutton_pressed")
#	show_crt_shader_checkbutton.connect("pressed", self, "show_crt_shader_checkbutton_pressed")
	done_button.connect("pressed", self, "done")

func show_blood_checkbutton_pressed():
	return

func done():
	Global.settings["show_blood"] = show_blood_checkbutton.pressed
	Global.settings["show_weather"] = show_weather_checkbutton.pressed
	Global.settings["show_crt_shader"] = show_crt_shader_checkbutton.pressed
	
	emit_signal("done")
