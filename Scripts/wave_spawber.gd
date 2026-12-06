extends Node2D

signal wave_started(n: int)

@export var enemy_scene: PackedScene
@export var spawn_radius: float = 300.0
@export var arena := Rect2(40, 40, 1072, 560)

const CHARGER := preload("res://Scences/charger.tscn")
const SHOOTER := preload("res://Scences/shooter.tscn")
const BOSS := preload("res://Scences/boss.tscn")
const WARNING := preload("res://Scripts/spawn_warning.gd")

const BOSS_EVERY := 5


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
		GameData.add_gold(wave * 2)
		var menu = get_tree().current_scene.get_node_or_null("UpgradeMenu")
		if menu:
			menu.open()
			await menu.chosen
	await get_tree().create_timer(2.0, false).timeout
	await _next_wave()
	_busy = false


func _player() -> Node2D:
	var p := get_tree().get_first_node_in_group("player") as Node2D
	if p == null or not p.visible:
		return null
	return p


func _next_wave()-> void:
	if _player() == null:
		return
	wave += 1
	wave_started.emit(wave)
	Audio.announce_wave(wave)

	if wave % BOSS_EVERY == 0:
		var hud = get_tree().current_scene.get_node_or_null("hud")
		if hud:
			hud.toast("BOSS WAVE")
		_spawn_at(BOSS, _spawn_point(_player().global_position), false, 40.0)
		await get_tree().create_timer(1.5, false).timeout
		for i in wave / BOSS_EVERY + 1:
			if _player() == null:
				return
			_spawn_at(enemy_scene, _spawn_point(_player().global_position), false)
		await get_tree().create_timer(0.8, false).timeout
		return

	var left := 2 + wave * 2
	while left > 0:
		var p := _player()
		if p == null:
			return
		var group := mini(left, randi_range(2, 3 + wave / 3))
		for i in group:
			_spawn_at(_pick_enemy(), _spawn_point(p.global_position), _roll_elite())
		left -= group
		if left > 0:
			await get_tree().create_timer(randf_range(2.0, 3.2), false).timeout
	await get_tree().create_timer(0.8, false).timeout


func _spawn_at(scene: PackedScene, pos: Vector2, elite: bool, size := 16.0) -> void:
	var w := WARNING.new()
	w.radius = size
	if elite:
		w.color = Color(0.9, 0.3, 1)
	w.global_position = pos
	get_parent().add_child(w)
	await get_tree().create_timer(0.7, false).timeout
	if not is_instance_valid(w):
		return
	w.queue_free()
	if _player() == null:
		return

	var e := scene.instantiate()
	e.global_position = pos
	e.speed *= 1.0 + wave * 0.04
	e.add_to_group("enemies")
	get_parent().add_child(e)
	e.health.set_max_health(e.health.max_health * (1.0 + wave * 0.1))
	if elite:
		e.make_elite()
	e.health.current_health = e.health.max_health


func _roll_elite() -> bool:
	if wave < 4:
		return false
	return randf() < minf(0.12 + (wave - 4) * 0.03, 0.35)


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
