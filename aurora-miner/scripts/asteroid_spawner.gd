extends Node2D

@export var asteroid_scene: PackedScene
@export var world_rect := Rect2(-2000, -2000, 4000, 4000)
@export var large_count := 6
@export var medium_count := 10
@export var small_count := 14
@export var safe_radius := 250.0  # keep the start area clear

func _ready():
	_spawn_many(Asteroid.Size.LARGE, large_count)
	_spawn_many(Asteroid.Size.MEDIUM, medium_count)
	_spawn_many(Asteroid.Size.SMALL, small_count)

func _random_point() -> Vector2:
	return Vector2(
		randf_range(world_rect.position.x, world_rect.end.x),
		randf_range(world_rect.position.y, world_rect.end.y))

func _spawn_many(size: Asteroid.Size, count: int):
	for i in count:
		var pos = _random_point()
		while pos.length() < safe_radius:
			pos = _random_point()
		var a: Asteroid = asteroid_scene.instantiate()
		a.size = size
		a.world_rect = world_rect
		a.position = pos
		add_child(a)
