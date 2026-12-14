extends Camera2D

export(Vector2) var defaultZoom = zoom
export(Vector2) var minZoom = Vector2.ONE * 0.2
export(Vector2) var maxZoom = Vector2.ONE * 1.0
export(float) var zoomStep = 0.1
export(float) var pinchSensitivity = 0.01

onready var rem_zoom_button = $"../CanvasLayer/all/bottom/remZoomButton"
onready var add_zoom_button = $"../CanvasLayer/all/bottom/addZoomButton"

var is_dragging: bool = false
var neededZoom: Vector2 = defaultZoom
var active_touches = {}
var prev_pinch_dist = 0.0
var shake_intensity: float = 0.0
var shake_duration: float = 0.0
var shake_timer: float = 0.0


func _init():
	add_to_group("camera")

func _ready():
	rem_zoom_button.connect("button_down", self, "_on_rem_zoom_button_button_down")
	add_zoom_button.connect("button_down", self, "_on_add_zoom_button_button_down")
#	yield(get_tree().create_timer(0.1), "timeout")
#	if get_tree().get_first_node_in_group("zombie"): global_position = get_tree().get_first_node_in_group("zombie").global_position

func shake(intensity: float = 2.0, duration: float = 0.3):
	shake_intensity = intensity
	shake_duration = duration
	shake_timer = duration

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		if Global.get_os() == "mobile": return 
		
		if Input.is_mouse_button_pressed(BUTTON_LEFT) || is_dragging:
			position -= event.relative * zoom 
		return
	
	if event is InputEventScreenTouch:
		if event.pressed:
			active_touches[event.index] = event.position
		else:
			active_touches.erase(event.index)
			
		if active_touches.size() == 2:
			var pts = active_touches.values()
			prev_pinch_dist = pts[0].distance_to(pts[1])
		else:
			prev_pinch_dist = 0.0
	
	elif event is InputEventScreenDrag:
		active_touches[event.index] = event.position
		
		if active_touches.size() == 2:
			var pts = active_touches.values()
			var current_dist = pts[0].distance_to(pts[1])
			
			if prev_pinch_dist > 0.0:
				var dist_diff = current_dist - prev_pinch_dist
				
				neededZoom -= Vector2.ONE * (dist_diff * pinchSensitivity * 0.5)
				
				neededZoom.x = clamp(neededZoom.x, minZoom.x, maxZoom.x)
				neededZoom.y = clamp(neededZoom.y, minZoom.y, maxZoom.y)
				
			prev_pinch_dist = current_dist
			return
		
		elif active_touches.size() == 1:
			position -= event.relative * zoom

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
	
	zoom = lerp(zoom, neededZoom, 12*delta)
	
	if shake_timer > 0.0:
		shake_timer -= delta
		var current_intensity = shake_intensity * (shake_timer / shake_duration)
		offset = Vector2(
			rand_range(-current_intensity, current_intensity),
			rand_range(-current_intensity, current_intensity)
		)
	else:
		offset = lerp(offset, Vector2.ZERO, 0.2 * delta)
