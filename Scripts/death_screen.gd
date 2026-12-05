extends CanvasLayer


@onready var wave_text: Label = $Panel/Center/VBox/WaveText
@onready var restart_btn: Button = $Panel/Center/VBox/RestartBtn



func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	restart_btn.pressed.connect(_on_restart)
	
func show_death(wave: int)-> void:
	wave_text.text = "You reached wave %d" % wave
	show()
	get_tree().paused = true
	
func _on_restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
	
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_accept"):
		_on_restart()
