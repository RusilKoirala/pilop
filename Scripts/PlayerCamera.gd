extends Camera2D

@export var target_path: NodePath
@export var follow_lerp: float = 12.0

var _target: Node2D

func _ready() -> void:
	make_current()
	if target_path:
		_target = get_node_or_null(target_path)

func _process(delta: float) -> void:
	if _target and is_instance_valid(_target):
		global_position = global_position.lerp(_target.global_position, follow_lerp* delta)
