extends CharacterBody2D

@export var turn_speed := 0.6
@export var max_speed := 40.0
@export var acceleration := 15.0
@export var max_move_distance := 5000.0
@export var slow_radius := 80.0
@export var arrive_distance := 6.0
@export var select_radius := 40.0  # how close to the ship you must press
@export var knockback := 40.0


var target := Vector2.ZERO
var has_target := false
var dragging := false
var drag_pos := Vector2.ZERO

func _unhandled_input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var mouse = get_global_mouse_position()
		if event.pressed and mouse.distance_to(global_position) <= select_radius:
			dragging = true
			drag_pos = mouse
			if event.pressed and mouse.distance_to(global_position) <= select_radius:
				dragging = true
				drag_pos = mouse
				get_tree().call_group("camera", "focus_on", self)
		elif not event.pressed and dragging:
			dragging = false
			target = _clamped_drag_target()
			has_target = true
			queue_redraw()
	elif event is InputEventMouseMotion and dragging:
		drag_pos = get_global_mouse_position()

func _clamped_drag_target() -> Vector2:
		return global_position + (drag_pos - global_position).limit_length(max_move_distance)

func _physics_process(delta):
	var desired_velocity := Vector2.ZERO
	if has_target:
		var to_target = target - global_position
		var dist = to_target.length()
		if dist <= arrive_distance:
			has_target = false
		else:
			var diff = angle_difference(rotation, to_target.angle())
			rotation += clamp(diff, -turn_speed * delta, turn_speed * delta)
			if abs(diff) < 0.1:
				var speed = max_speed * clamp(dist / slow_radius, 0.0, 1.0)
				desired_velocity = Vector2.RIGHT.rotated(rotation) * speed
				velocity = velocity.move_toward(desired_velocity, acceleration * delta)
				move_and_slide()
	
	for i in  get_slide_collision_count():
		var c = get_slide_collision(i)
		var other = c.get_collider()
		if other is Asteroid:
			var n = c.get_normal()
			velocity = n * knockback * other.push # shoved back
			has_target = false # orders cancelled
			other.bump(-n)
			break
			
	if dragging:
		queue_redraw()
		
	

func _draw():
	if dragging:
		var end = to_local(_clamped_drag_target())
		draw_dashed_line(Vector2.ZERO, end, Color.WHITE, 2.0, 8.0)
		draw_circle(end, 4.0, Color.WHITE)
