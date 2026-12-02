extends Node2D

@export var planets : Array[CollisionObject2D]

var playing_cutscene := true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play_cutscene()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept") and playing_cutscene:
		playing_cutscene = false
		start_gameplay()

func play_cutscene()->void:
	%Player.set_zoom(Global.zoomCutscene)

func start_gameplay()->void:
	%Player.set_zoom(Global.zoomGameplay)
