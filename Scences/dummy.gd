extends CharacterBody2D

@onready var health: HealthComponent = $Health
@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	health.damaged.connect(_on_damaged)
	health.died.connect(_on_died)


func _on_damaged(_amount: float, current: float, _max: float) -> void:
	print("dummy hp: ", current)
	sprite.modulate = Color(3, 3, 3)
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.12)


func _on_died() -> void:
	queue_free()
