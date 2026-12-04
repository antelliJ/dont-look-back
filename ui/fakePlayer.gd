extends CharacterBody2D

@onready var player_bounds: CollisionShape2D = $"../PlayerBounds/Shape"
var safe_pos : Vector2 = Vector2.ZERO
var was_pressing := false 

@export_group("Bounce Physics")
@export var base_bounce_force: float = -450.0
@export var super_bounce_force: float = -700.0
@export var gravity: float = 1200.0

@export_group("Tilt & Horizontal Movement")
@export var max_tilt_angle: float = 35.0 # Degrees
@export var tilt_speed: float = 180.0
@export var tilt_return_speed: float = 120.0
@export var horizontal_boost: float = 400.0
@export var air_friction: float = 150.0

@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
var col_height_default : float = 82.0
var col_height_sprung : float = 46

@onready var spring_sprite: Sprite2D = $SpringSprite
var scale_y_default := 2.875
var scale_y_sprung := 2.28
var scale_y_target := scale_y_default

var twist_target := 0.0

const SPEED = 300.0
const JUMP_VELOCITY = -400.0


var current_tilt: float = 0.0

var is_offscreen : bool = false

# when tension just released a big jump can happen
var tension_released : bool = false

func _ready() -> void:
	safe_pos = position

func reset_char() -> void:
	position = safe_pos # Vector2(500, 170)
	velocity = Vector2.ZERO
	current_tilt = 0.0

func play_death() -> void:
	#respawn ig and later reset camera
	reset_char()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	var time_elapsed : float = Time.get_ticks_msec()
	var is_pressing : bool = sin(time_elapsed/100) < 0
	
	
	if not is_on_floor():
		velocity += get_gravity() * delta


	# Get the input direction and handle the movement/deceleration.
	#var direction := Input.get_axis("ui_left", "ui_right")
	##print(get_viewport().get_mouse_position())
	#var mouse_percent := get_viewport().get_mouse_position().x / get_viewport().get_visible_rect().size.x
	#(get_viewport().get_visible_rect().size.x / 4)
	#mouse_percent = clamp(mouse_percent, 0.25, 0.75)
	##var direction := remap(mouse_percent, 0.25, 0.75, -1, 1)
	#
	#
	#if direction:
		#current_tilt += direction * tilt_speed * delta
		#current_tilt = clamp(current_tilt, -max_tilt_angle, max_tilt_angle)
	#else:
		#current_tilt = move_toward(current_tilt, 0.0, tilt_return_speed * delta)
		#
	var mouse_position := get_global_mouse_position()
	#var target_tilt := 0.0
	
	var mouse_offset := mouse_position.x - global_position.x
	
	var target_tilt := clampf(mouse_offset*0.5, -max_tilt_angle, max_tilt_angle)
	
	current_tilt = move_toward(current_tilt, target_tilt, tilt_speed * delta)

	rotation_degrees = current_tilt
	rotation_degrees = current_tilt
	
	velocity.x = move_toward(velocity.x, 0.0, air_friction*delta)
	var bounce_power := base_bounce_force
	#if Input.is_action_pressed("ui_accept"):
	if is_pressing:
		was_pressing = true
		#bounce_power = super_bounce_force
		collision_shape_2d.shape.height = col_height_sprung
		scale_y_target = scale_y_sprung
	#elif Input.is_action_just_released("ui_accept"):
	elif !is_pressing and was_pressing:
		was_pressing = false
		#bounce_power = super_bounce_force
		tension_released = true
		$TensionTime.start()
	else:
		#bounce_power = base_bounce_force
		collision_shape_2d.shape.height = col_height_default
		scale_y_target = scale_y_default
	bounce_power = super_bounce_force if tension_released else base_bounce_force
	
	spring_sprite.scale.y = lerp(spring_sprite.scale.y, scale_y_target, delta*20)
	
	
	
	#bounce on ground hit
	#print(velocity.length())
	if is_on_floor():
		
		var launch_angle := deg_to_rad(current_tilt)
		velocity.y = cos(launch_angle) * bounce_power
		velocity.x = sin(launch_angle) * abs(bounce_power) * (horizontal_boost / 450.0)
	#elif (velocity.length() > 300):
	else:
		# move x velocity in dir of tilt multiplied
		#var launch_angle := deg_to_rad(current_tilt)
		#velocity.y = cos(launch_angle) * velocity.y
		#velocity.x = sin(launch_angle) * velocity.x
		#twist_target = (transform.x * launch_angle * SPEED).x
		#velocity.x = lerp(velocity.x, twist_target, delta*4)
		
		
		var tilt_ratio := current_tilt / max_tilt_angle
		var target_x := tilt_ratio * horizontal_boost
		velocity.x = move_toward(velocity.x, target_x, air_friction * delta)
		
		#maybe make these exports?
		var air_thrust := 200.0
		var max_air_speed := 900.0
		var air_drag := 0.2
		var thrust_direction := Vector2.UP.rotated(rotation)
		velocity += thrust_direction * air_thrust * delta
		velocity = velocity.move_toward(Vector2.ZERO, air_drag * delta)
		
		if velocity.length() > max_air_speed:
			velocity = velocity.normalized() * max_air_speed
		
	move_and_slide()
	
	#player_bounds.shape.
	var lhs : float = player_bounds.global_position.x - (player_bounds.shape.size.x / 2)
	var rhs : float = (player_bounds.global_position.x + (player_bounds.shape.size.x / 2))
	if global_position.x > rhs:
		global_position.x = lhs
	elif global_position.x < lhs:
		global_position.x = rhs


func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	is_offscreen = true
	await get_tree().create_timer(0.8)
	if is_offscreen:
		play_death()


func _on_visible_on_screen_notifier_2d_screen_entered() -> void:
	is_offscreen = false


func _on_tension_time_timeout() -> void:
	tension_released = false

func set_zoom(value: float) -> void:
	var desiredZoom := Vector2(value, value)
	create_tween().tween_property($Camera2D, "zoom", desiredZoom, 0.3)
