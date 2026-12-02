extends Node2D

signal wave_started(n: int)

@export var enemy_scene: PackedScene
@export var spawn_radius: float = 300.0


var wave := 0
var _spawning := false

func _ready() -> void:
	pass
 
func _process(delta: float) -> void:
	if _spawning:
		return
	if get_tree().get_nodes_in_group("enemies").is_empty():
		_spawning = true
		await get_tree().create_timer(2.0).timeout
		_next_wave()
		_spawning = false

func _next_wave()-> void:
	wave += 1
	wave_started.emit(wave)
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	for i in 2 + wave * 2:
		var e:= enemy_scene.instantiate()
		var angle := randf() * TAU
		e.global_position = player.global_position + Vector2.RIGHT.rotated(angle) * spawn_radius
		e.add_to_group("enemies")
		get_parent().add_child.call_deferred(e)
	
