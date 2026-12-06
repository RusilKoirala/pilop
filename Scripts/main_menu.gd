extends CanvasLayer


func _ready() -> void:
	Audio.music(Audio.menu_music)


func _on_play_button_pressed()-> void:
	get_tree().change_scene_to_file("res://Scences/main.tscn")


func _on_quit_button_pressed()-> void:
	get_tree().quit()
