extends Area2D

@export var speed: float = 220.0
@export var use_nearest_segment: bool = false

@onready var line: Line2D = $Line2D

var _bodies_on_belt: Array[CharacterBody2D] = []


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _physics_process(_delta: float) -> void:
	if line == null or line.get_point_count() < 2:
		return

	for body in _bodies_on_belt:
		if not is_instance_valid(body):
			continue

		var dir := _get_direction_for_body(body)
		var belt_velocity := dir * speed

		# Add conveyor velocity onto the body's existing velocity
		body.velocity += belt_velocity


func _get_direction_for_body(body: Node2D) -> Vector2:
	var count := line.get_point_count()

	if not use_nearest_segment or count == 2:
		var start_pos := line.to_global(line.get_point_position(0))
		var end_pos := line.to_global(line.get_point_position(count - 1))
		return (end_pos - start_pos).normalized()

	# Multi-point Line2D: find the closest segment to the player
	var local_body_pos := line.to_local(body.global_position)
	var best_dist_sq := INF
	var best_dir := Vector2.RIGHT

	for i in range(count - 1):
		var a := line.get_point_position(i)
		var b := line.get_point_position(i + 1)
		var closest := Geometry2D.get_closest_point_to_segment(local_body_pos, a, b)
		var dist_sq := local_body_pos.distance_squared_to(closest)

		if dist_sq < best_dist_sq:
			best_dist_sq = dist_sq
			var global_a := line.to_global(a)
			var global_b := line.to_global(b)
			best_dir = (global_b - global_a).normalized()

	return best_dir


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body not in _bodies_on_belt:
		_bodies_on_belt.append(body)


func _on_body_exited(body: Node2D) -> void:
	_bodies_on_belt.erase(body)
