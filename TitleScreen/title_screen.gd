extends Control

@onready var fake_player: CharacterBody2D = $FakePlayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#Transition.playTransitionPath("")
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var time_elapsed : float = Time.get_ticks_msec()


func _on_start_btn_pressed() -> void:
	Global.audioManager.play("res://audio/sfx/Success4.wav")
	Global.start_game()


func _on_settings_btn_pressed() -> void:
	#$PauseMenu.show()
	#Global.toggle_settings.emit()
	Global.audioManager.play("res://audio/sfx/GenericButton2.wav")
	Global.pauseGameSignal.emit(Global.gamePaused)


func _on_quit_btn_pressed() -> void:
	get_tree().quit()
