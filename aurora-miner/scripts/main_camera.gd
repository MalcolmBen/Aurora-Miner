extends Camera2D

@export var follow_smoothing := 2.5
@export var zoom_step := 0.1
@export var min_zoom := 0.3
@export var max_zoom := 3.0

var follow_target: Node2D = null
var panning := false

func _ready():
	add_to_group("camera")
	position_smoothing_enabled = true
	position_smoothing_speed = follow_smoothing

func focus_on(node: Node2D):
	follow_target = node

func _process(_delta):
	if follow_target and not panning:
		global_position = follow_target.global_position

func _unhandled_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			panning = event.pressed
			position_smoothing_enabled = not panning
			if panning:
				follow_target = null
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom(1.0 + zoom_step)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom(1.0 - zoom_step)
	elif event is InputEventMouseMotion and panning:
		position -= event.relative / zoom.x
	elif event is InputEventMagnifyGesture:
		_zoom(event.factor)

func _zoom(factor: float):
	var z = clamp(zoom.x * factor, min_zoom, max_zoom)
	zoom = Vector2(z, z)
