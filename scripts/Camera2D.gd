extends Camera2D

export(Vector2) var defaultZoom = zoom
export(Vector2) var minZoom = Vector2.ONE * 0.2
export(Vector2) var maxZoom = Vector2.ONE * 1.0
export(float) var zoomStep = 0.1

var neededZoom: Vector2 = defaultZoom

onready var rem_zoom_button = $"../CanvasLayer/all/bottom/remZoomButton"
onready var add_zoom_button = $"../CanvasLayer/all/bottom/addZoomButton"


var is_dragging: bool = false

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		if Input.is_mouse_button_pressed(BUTTON_LEFT):
			position -= event.relative*zoom
	
	elif event is InputEventMouseMotion && is_dragging:
		position -= event.relative/(zoom*2.0)
	
#	elif event is InputEventScreenDrag:
#		position -= event.relative/(zoom*2.0)

func _ready():
	rem_zoom_button.connect("button_down", self, "_on_rem_zoom_button_button_down")
	add_zoom_button.connect("button_down", self, "_on_add_zoom_button_button_down")

func _process(delta):
	if Input.is_action_just_pressed("ADD_ZOOM"):
		neededZoom -= Vector2.ONE*zoomStep
	elif Input.is_action_just_pressed("REM_ZOOM"):
		neededZoom += Vector2.ONE*zoomStep
	
	if rem_zoom_button.is_pressed():
		neededZoom += Vector2.ONE * zoomStep * delta * 10.0
	elif add_zoom_button.is_pressed():
		neededZoom -= Vector2.ONE * zoomStep * delta * 10.0
	
	neededZoom.x = clamp(neededZoom.x, minZoom.x, maxZoom.x)
	neededZoom.y = clamp(neededZoom.y, minZoom.y, maxZoom.y)
	
	zoom = lerp(zoom, neededZoom, 5*delta)
