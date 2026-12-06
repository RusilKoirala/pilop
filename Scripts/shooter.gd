extends Enemy

const BULLET := preload("res://Scences/bullet.tscn")

@export var keep_distance: float = 180.0
@export var shoot_every: float = 1.8
@export var bullet_speed: float = 170.0

var _shoot_t := 1.0
var _strafe := 1.0


func _ready() -> void:
	super()
	_strafe = 1.0 if randf() < 0.5 else -1.0
	_shoot_t = randf_range(0.8, shoot_every)


func _get_move(delta: float) -> Vector2:
	var to_player := target.global_position - global_position
	var dist := to_player.length()
	var dir := to_player.normalized()

	_shoot_t -= delta
	if _shoot_t <= 0.0:
		_shoot_t = shoot_every
		_shoot(dir)

	if dist > keep_distance + 40.0:
		return dir * speed
	if dist < keep_distance - 40.0:
		return -dir * speed
	return dir.orthogonal() * _strafe * speed * 0.6


func _shoot(dir: Vector2) -> void:
	sprite.modulate = Color(0.6, 1.5, 2)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.2)
	Audio.play(&"shoot")
	if elite:
		for a in [-0.25, 0.0, 0.25]:
			_fire(dir.rotated(a))
	else:
		_fire(dir)


func _fire(dir: Vector2) -> void:
	var b := BULLET.instantiate()
	b.global_position = global_position
	b.velocity = dir * bullet_speed
	b.source_node = self
	get_tree().current_scene.add_child(b)
