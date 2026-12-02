extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Transition.playTransitionPath("")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var time_elapsed : float = Time.get_ticks_msec()


func _on_start_btn_pressed() -> void:
	Global.start_game()


func _on_settings_btn_pressed() -> void:
	pass # Replace with function body.


func _on_quit_btn_pressed() -> void:
	pass # Replace with function body.
