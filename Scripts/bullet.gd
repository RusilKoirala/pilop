extends HitboxComponent

var velocity := Vector2.ZERO
var _life := 4.0

# bullet made not have made weapon for it
func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	position += velocity * delta
	rotation = velocity.angle()
	_life -= delta
	if _life <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body is TileMapLayer or body is StaticBody2D:
		Audio.play(&"bullet_wall")
		queue_free()

func on_hit() -> void:
	queue_free()
