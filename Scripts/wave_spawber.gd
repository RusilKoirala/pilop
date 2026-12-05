extends Node2D

signal wave_started(n: int)

@export var enemy_scene: PackedScene
@export var spawn_radius: float = 300.0


var wave := 0
var _busy := false

func _process(_delta: float) -> void:
	if _busy:
		return
	if get_tree().get_nodes_in_group("enemies").is_empty():
		_between_waves()

func _between_waves() -> void:
	_busy = true
	if wave > 0:
		var menu = get_tree().current_scene.get_node_or_null("UpgradeMenu")
		if menu:
			menu.open()
			await menu.chosen
	await get_tree().create_timer(2.0).timeout
	_next_wave()
	_busy = false

func _next_wave()-> void:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null or not player.visible:
		return
	wave += 1
	wave_started.emit(wave)
	for i in 2 + wave * 2:
		var e:= enemy_scene.instantiate()
		var angle := randf() * TAU
		e.global_position = player.global_position + Vector2.RIGHT.rotated(angle) * spawn_radius
		e.add_to_group("enemies")
		get_parent().add_child(e)
