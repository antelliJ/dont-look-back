extends CanvasLayer
class_name textConstruct


@onready var main_container :Control= $MainContainer
@onready var start : TextureRect = $MainContainer/MarginContainer/HBoxContainer/Speaker
@onready var label :Label= $MainContainer/MarginContainer/HBoxContainer/Speech
@onready var end :Label= $MainContainer/MarginContainer/HBoxContainer/End
const CHAR_READ_SPEED = .05

enum State {
	READY,
	READING,
	FINISHED
}

var tween
var current_state = State.READY
var text_queue = []

signal finished

# Called when the node enters the scene tree for the first time.
func _ready():
	hide_textbox()
	
	#queue_text("Test")
	#display_text()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	match current_state:
		State.READY:
			if !text_queue.is_empty():
				display_text()
			else:
				hide_textbox()
		State.READING:
			if Input.is_action_just_pressed("ui_accept"):
				label.visible_ratio = 1.0
				end.text = "v"
				if tween:
					tween.stop()
				change_state(State.FINISHED)
		State.FINISHED:
			if Input.is_action_just_pressed("ui_accept"):
				change_state(State.READY)
				hide_textbox()


func change_state(new_state: State):
	current_state = new_state
	
func queue_text(next_text: String):
	text_queue.push_back(next_text)

func hide_textbox():
	label.text = ""
	end.text = ""
	main_container.hide()
	
func show_textbox():
	main_container.show()

#only call once is ready
func add_speaker(image_path : String):
	if start != null:
		var texture := load(image_path)
		#texture.get_image()
		start.texture = texture

func display_text():
	var next_text = text_queue.pop_front()
	label.visible_ratio = 0.0
	label.text = next_text
	change_state(State.READING)
	show_textbox()
	
	tween = create_tween()
	tween.set_trans(Tween.TRANS_LINEAR)
	tween.tween_property(label, "visible_ratio", 1.0, len(next_text) * CHAR_READ_SPEED)
	
	await tween.finished
	end.text = "v"
	change_state(State.FINISHED) #0
	finished.emit()
