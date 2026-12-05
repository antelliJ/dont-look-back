extends Node2D

@export var planets : Array[CollisionObject2D]

@onready var text_construct: textConstruct = $TextConstruct

var playing_cutscene := true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	play_cutscene()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept") and playing_cutscene and (text_construct.text_queue.size() <= 1):
		playing_cutscene = false
		start_gameplay()

func play_cutscene()->void:
	%Player.set_zoom(Global.zoomCutscene)
	%Player.process_mode = Node.PROCESS_MODE_DISABLED
	text_construct.add_speaker("res://Assets/ducky.png")
	text_construct.queue_text("Wow that truck really forgot us here")
	text_construct.queue_text("I need to get back to the postal service")
	text_construct.queue_text("I'm going to go in through the roof")
	text_construct.show_textbox()

func start_gameplay()->void:
	%Player.set_zoom(Global.zoomGameplay)
	%Player.process_mode = Node.PROCESS_MODE_INHERIT


func _on_area_2d_body_entered(body: Node2D) -> void:
#	Go to next scene
	Transition.playTransitionPath("res://factoryPlace/factory.tscn")
