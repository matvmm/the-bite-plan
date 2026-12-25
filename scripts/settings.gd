extends Control

onready var show_blood_checkbutton = $vbox/show_blood_checkbutton
onready var show_weather_checkbutton = $vbox/show_weather_checkbutton
onready var show_crt_shader_checkbutton = $vbox/show_crt_shader_checkbutton
onready var sound_volume_slider = $vbox/sound_volume/sound_volume_slider
onready var music_volume_slider = $vbox/music_volume/music_volume_slider
onready var done_button = $vbox/done_button
onready var reset_saves_button = $reset_saves_button
onready var ver = $ver

signal done


func _ready():
	ver.text = Global.ver
	
	show_blood_checkbutton.pressed = Global.settings["show_blood"]
	show_weather_checkbutton.pressed = Global.settings["show_weather"]
	show_crt_shader_checkbutton.pressed = Global.settings["show_crt_shader"]
	sound_volume_slider.value = Global.settings["sound_volume"]
	music_volume_slider.value = Global.settings["music_volume"]
	
#	show_blood_checkbutton.connect("pressed", self, "show_blood_checkbutton_pressed")
#	show_weather_checkbutton.connect("pressed", self, "show_weather_checkbutton_pressed")
#	show_crt_shader_checkbutton.connect("pressed", self, "show_crt_shader_checkbutton_pressed")
	done_button.connect("pressed", self, "done")
	reset_saves_button.connect("pressed", SaveManager, "reset_saves")

func show_blood_checkbutton_pressed():
	return

func done():
	Global.settings["show_blood"] = show_blood_checkbutton.pressed
	Global.settings["show_weather"] = show_weather_checkbutton.pressed
	Global.settings["show_crt_shader"] = show_crt_shader_checkbutton.pressed
	Global.settings["sound_volume"] = sound_volume_slider.value
	Global.settings["music_volume"] = music_volume_slider.value
	
	if sound_volume_slider.value == sound_volume_slider.min_value: Global.settings["sound_volume"] = -99.0
	if music_volume_slider.value == music_volume_slider.min_value: Global.settings["music_volume"] = -99.0
	
	SaveManager.save_game()
	SaveManager.set_day(9)
	SaveManager.load_game()
	Global.emit_signal("updateSettings")
	
	emit_signal("done")
