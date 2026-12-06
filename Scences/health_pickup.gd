extends Area2D


@export var heal_amount: float = 15.0
@export var magnet_range: float = 110.0
@export var magnet_speed: float = 260.0
var _t := 0.0
var _player: Node2D
var _pull := 0.0
var _taken := false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	heal_amount *= 1.0 + GameData.perm.start_heal * 0.2

func _process(delta: float) -> void:
	_t += delta* 4.0
	$Sprite2D.position.y = sin(_t) * 2.0

	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
		return
	var dist := global_position.distance_to(_player.global_position)
	if dist < magnet_range or _pull > 0.0:
		_pull = minf(_pull + delta * 3.0, 1.0)
		global_position = global_position.move_toward(_player.global_position, magnet_speed * _pull * delta)
	if dist < 14.0:
		_grab(_player)

func _on_body_entered(body: Node2D)-> void:
	if body is PlayerController:
		_grab(body)


func _grab(p) -> void:
	if _taken:
		return
	_taken = true
	Audio.play(&"heal")
	p.health.heal(heal_amount)
	queue_free()
