extends Node2D

@export var randomStrength := 15.0
@export var shakeFade := 5.0
var is_small_shaking = true
@onready var camera: Camera2D = $Camera2D

@export var smallShakeStrength := 1.0

var shake_strength := 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	is_small_shaking = true
	$Truck/AudioStreamPlayer2D.volume_db = Global.audioManager.AudioVol-10
	$AnimationPlayer.play("RESET")
	$AnimationPlayer.play("boxFalloff")
	
	$AnimationPlayer.animation_finished.connect(anim_finished)

func apply_shake():
	shake_strength = randomStrength
	Global.audioManager.play("res://audio/sfx/shake_carpet.wav")

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if shake_strength > 0:
		shake_strength = lerpf(shake_strength, 0, shakeFade*delta)
		camera.offset = randVector(shake_strength)
	
	if is_small_shaking:
		camera.offset += randVector(smallShakeStrength)

func randVector(amp:float) -> Vector2:
	return Vector2(
			randf_range(-amp, amp),
			randf_range(-amp, amp)
		)

func stop_small_shakes()->void:
	is_small_shaking = false


func anim_finished(name: String)->void:
	Global.play_cutscenes = false
	Global.start_game()
