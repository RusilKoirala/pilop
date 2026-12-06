extends Enemy

const BULLET := preload("res://Scences/bullet.tscn")
const DAGGER_DROP := preload("res://Scripts/dagger_pickup.gd")

@export var charge_speed: float = 420.0
@export var bullet_speed: float = 150.0

enum { CHASE, WINDUP, CHARGE, RING, REST }

var _state := CHASE
var _timer := 2.0
var _dir := Vector2.ZERO
var _charges_left := 0
var _rings_left := 0
var _next_is_ring := false
var _angry := false


func _ready() -> void:
	super()
	add_to_group("boss")
	health.damaged.connect(_on_damaged)
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(0.6)
	Audio.play(&"slam")


func _on_damaged(_a: float, current: float, maximum: float) -> void:
	if _angry or current > maximum * 0.5:
		return
	_angry = true
	modulate = Color(1.5, 0.7, 0.7)
	speed *= 1.3
	charge_speed *= 1.15


func _get_move(delta: float) -> Vector2:
	_timer -= delta
	match _state:
		CHASE:
			if _timer <= 0.0:
				if _next_is_ring:
					_state = RING
					_rings_left = 3 if _angry else 2
					_timer = 0.4
					sprite.modulate = Color(0.6, 1.5, 2)
				else:
					_charges_left = 3
					_start_windup()
				_next_is_ring = not _next_is_ring
			return global_position.direction_to(target.global_position) * speed

		WINDUP:
			_dir = global_position.direction_to(target.global_position)
			if _timer <= 0.0:
				_state = CHARGE
				_timer = 0.45
			return Vector2.ZERO

		CHARGE:
			if _timer <= 0.0 or get_slide_collision_count() > 0:
				if get_slide_collision_count() > 0:
					Audio.play(&"slam")
					var cam := get_viewport().get_camera_2d()
					if cam and cam.has_method("add_trauma"):
						cam.add_trauma(0.35)
				_charges_left -= 1
				if _charges_left > 0:
					_start_windup()
				else:
					_rest()
			return _dir * charge_speed

		RING:
			if _timer <= 0.0:
				_ring()
				_rings_left -= 1
				_timer = 0.55
				if _rings_left <= 0:
					_rest()
			return Vector2.ZERO

		REST:
			if _timer <= 0.0:
				_state = CHASE
				_timer = randf_range(1.2, 2.0)
			return global_position.direction_to(target.global_position) * speed * 0.3
	return Vector2.ZERO


func _start_windup() -> void:
	_state = WINDUP
	_timer = 0.3 if _angry else 0.45
	sprite.modulate = Color(2, 0.5, 0.5)
	Audio.play(&"windup")


func _rest() -> void:
	_state = REST
	_timer = 1.0 if _angry else 1.4
	sprite.modulate = Color.WHITE


func _ring() -> void:
	Audio.play(&"shoot")
	var n := 16 if _angry else 12
	var off := randf() * TAU
	for i in n:
		var b := BULLET.instantiate()
		b.global_position = global_position
		b.velocity = Vector2.RIGHT.rotated(off + TAU * i / n) * bullet_speed
		b.source_node = self
		get_tree().current_scene.add_child(b)


func _on_died() -> void:
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(1.0)
	if not GameData.daggers:
		var d := DAGGER_DROP.new()
		d.global_position = global_position
		get_tree().current_scene.add_child.call_deferred(d)
	super()
