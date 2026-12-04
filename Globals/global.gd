extends Node

enum GameStates {MENU, PLAYING, STATS}
enum GameWinStates {UNKNOWN, WON, LOST}
signal toggle_settings

@export var audioManager : AudioManager

# Called when the node enters the scene tree for the first time.
@export var settings_scene : PackedScene
var settings_open : bool = false
var setting_node : Node

var GameState : GameStates = GameStates.MENU
var GameWon : GameWinStates = GameWinStates.UNKNOWN

var gamePaused : bool = false
#@onready var pause_menu: Control = $PauseMenu
signal pauseGameSignal(open:bool)

var zoomCutscene := 1.285
var zoomGameplay := 0.55

var level : int = 0
var play_cutscenes : bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	toggle_settings.connect(toggle_settings_view)
	pauseGameSignal.connect(toggle_pause)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle_pause(!gamePaused)

func toggle_pause(toOpen:bool)->void:
	gamePaused = !gamePaused
	#pause_menu.visible = gamePaused
	get_tree().paused = gamePaused
	toggle_settings_view()
	
func toggle_settings_view() -> void:
	if !settings_open:
		setting_node = settings_scene.instantiate()
		settings_open = true
		setting_node.show()
		#add_child(setting_node)
		get_tree().root.add_child(setting_node)
		return
	#otherwise
	if is_instance_valid(setting_node):
		setting_node.queue_free()
		settings_open = false

func start_game() -> void:
	level = 0
	if level == 0:
		if play_cutscenes:
			var game_scene : String = "res://street/entryCutscene.tscn"
			Transition.playTransitionPath(game_scene)
		else:
			var game_scene : String = "res://main.tscn"
			Transition.playTransitionPath(game_scene)

func _on_continue_btn_pressed() -> void:
	gamePaused = false
	#pause_menu.visible = gamePaused
	get_tree().paused = gamePaused 
