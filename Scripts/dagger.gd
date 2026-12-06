extends HitboxComponent

const TEX := preload("res://Assets/Tiles/tile_0103.png")

var velocity := Vector2.ZERO
var pierce := 2
var _life := 1.2


func _ready() -> void:
	add_to_group("hitbox")
	collision_layer = 16
	collision_mask = 1
	knockback_force = 120.0

	var s := Sprite2D.new()
	s.texture = TEX
	s.scale = Vector2(1.4, 1.4)
	s.rotation = PI / 2
	add_child(s)

	var c := CollisionShape2D.new()
	var shape := CircleShape2D.new()
	shape.radius = 7.0
	c.shape = shape
	add_child(c)

	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += velocity * delta
	rotation = velocity.angle()
	_life -= delta
	if _life < 0.25:
		modulate.a = _life / 0.25
	if _life <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body is TileMapLayer or body is StaticBody2D:
		Audio.play(&"bullet_wall")
		queue_free()

func on_hit() -> void:
	pierce -= 1
	if pierce <= 0:
		queue_free()
