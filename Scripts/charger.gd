extends Enemy

@export var charge_speed: float = 360.0
@export var charge_range: float = 170.0
@export var windup_time: float = 0.5
@export var charge_time: float = 0.4
@export var rest_time: float = 0.7

enum { CHASE, WINDUP, CHARGE, REST }

var _state := CHASE
var _timer := 0.0
var _dir := Vector2.ZERO


func make_elite() -> void:
	super()
	windup_time *= 0.6
	charge_speed *= 1.3


func _get_move(delta: float) -> Vector2:
	_timer -= delta
	match _state:
		CHASE:
			if global_position.distance_to(target.global_position) < charge_range:
				_state = WINDUP
				_timer = windup_time
				sprite.modulate = Color(2, 0.5, 0.5)
				Audio.play(&"windup")
			return global_position.direction_to(target.global_position) * speed

		WINDUP:
			_dir = global_position.direction_to(target.global_position)
			if _timer <= 0.0:
				_state = CHARGE
				_timer = charge_time
			return Vector2.ZERO
		CHARGE:
			if _timer <= 0.0 or get_slide_collision_count() > 0:
				if get_slide_collision_count() > 0:
					Audio.play(&"slam")
				_state = REST
				_timer = rest_time
				sprite.modulate = Color.WHITE
			return _dir * charge_speed
		REST:
			if _timer <= 0.0:
				_state = CHASE
			return Vector2.ZERO
	return Vector2.ZERO
