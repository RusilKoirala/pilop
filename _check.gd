extends SceneTree
func _init():
	for f in ["pressure_drone", "pressure_pulse", "heartbeat", "whoosh_1"]:
		print(f, " loop=", load("res://Assets/Audio/%s.wav" % f).loop_mode)
	var a = load("res://Scences/audio.tscn").instantiate()
	print("swing ", a.get_node("swing").stream.get_list_stream(0).resource_path)
	print(AudioServer.get_bus_volume_db(1), " ", AudioServer.get_bus_volume_db(2))
	quit()
