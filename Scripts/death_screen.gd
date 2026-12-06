extends CanvasLayer


@onready var wave_text: Label = $Panel/Center/VBox/WaveText
@onready var restart_btn: Button = $Panel/Center/VBox/RestartBtn

const Shop := preload("res://Scripts/shop.gd")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	restart_btn.pressed.connect(_on_restart)
	
func show_death(wave: int)-> void:
	GameData.end_run(wave)
	Audio.music(null, 1.5)
	Audio.play(&"death")
	wave_text.text = "You have reached %d\nGold: %d" % [wave, GameData.gold]
	show()
	get_tree().paused = true
	
	
	
func _on_restart() -> void:
	hide()
	get_tree().current_scene.add_child(Shop.new())
	
func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_accept"):
		_on_restart()
