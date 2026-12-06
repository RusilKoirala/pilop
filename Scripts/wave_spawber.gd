extends Node2D

signal wave_started(n: int)

@export var enemy_scene: PackedScene
@export var spawn_radius: float = 300.0
@export var arena := Rect2(40, 40, 1072, 560)

const CHARGER := preload("res://Scences/charger.tscn")
const SHOOTER := preload("res://Scences/shooter.tscn")


var wave := 0
var _busy := false


func _ready() -> void:
	Audio.music(Audio.game_music)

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
	Audio.announce_wave(wave)
	for i in 2 + wave * 2:
		var e := _pick_enemy().instantiate()
		e.global_position = _spawn_point(player.global_position)
		e.speed *= 1.0 + wave * 0.04
		e.add_to_group("enemies")
		get_parent().add_child(e)
		e.health.set_max_health(e.health.max_health * (1.0 + wave * 0.1))
		e.health.current_health = e.health.max_health


func _pick_enemy() -> PackedScene:
	var r := randf()
	if wave >= 3 and r < 0.25:
		return SHOOTER
	if wave >= 2 and r < 0.5:
		return CHARGER
	return enemy_scene


func _spawn_point(player_pos: Vector2) -> Vector2:
	for i in 10:
		var p := player_pos + Vector2.RIGHT.rotated(randf() * TAU) * spawn_radius
		if arena.has_point(p):
			return p
	var far := arena.position
	for c in [arena.position, arena.end, Vector2(arena.end.x, arena.position.y), Vector2(arena.position.x, arena.end.y)]:
		if c.distance_to(player_pos) > far.distance_to(player_pos):
			far = c
	var jitter := Vector2(randf_range(-40, 40), randf_range(-40, 40))
	return (far + jitter).clamp(arena.position, arena.end)
