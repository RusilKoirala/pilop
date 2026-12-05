extends Area2D


@export var heal_amount: float = 15.0
var _t := 0.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
func _process(delta: float) -> void:
	_t += delta* 4.0
	$Sprite2D.position.y = sin(_t) * 2.0
	
func _on_body_entered(body: Node2D)-> void:
	if body is PlayerController:
		body.health.heal(heal_amount)
		queue_free()
