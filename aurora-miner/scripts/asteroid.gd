class_name Asteroid
extends CharacterBody2D


enum Size { SMALL, MEDIUM, LARGE }

# scale, speed range (pixels/sec), how hard it shoves the ship
const SIZE_DATA = {
	Size.SMALL:  {"scale": 0.5,  "speed": Vector2(25, 40), "push": 0.4},
	Size.MEDIUM: {"scale": 0.75, "speed": Vector2(12, 22), "push": 0.7},
	Size.LARGE:  {"scale": 1.0,  "speed": Vector2(4, 10),  "push": 1.0},
}

@export var size: Size = Size.LARGE
@export var max_spin := 0.3  # radians/sec

var world_rect := Rect2(-2000, -2000, 4000, 4000)
var push := 1.0
var spin := 0.0

@onready var sprite = $Sprite2D

func _ready():
	add_to_group("asteroids")
	var data = SIZE_DATA[size]
	scale = Vector2.ONE * data["scale"]
	push = data["push"]
	velocity = Vector2.RIGHT.rotated(randf() * TAU) * randf_range(data["speed"].x, data["speed"].y)
	spin = randf_range(-max_spin, max_spin)

func _physics_process(delta):
	sprite.rotation += spin * delta
	var collision = move_and_collide(velocity * delta)
	if collision:
		velocity = velocity.bounce(collision.get_normal())
	# wrap around the edges of the world so they never drift away forever
	position.x = wrapf(position.x, world_rect.position.x, world_rect.end.x)
	position.y = wrapf(position.y, world_rect.position.y, world_rect.end.y)

func bump(dir: Vector2):
	# new direction, same speed
	velocity = dir * velocity.length()  # new direction, same speed
