extends CharacterBody2D

@onready var health: HealthComponent = $Health


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("quick_attack"):
		health.damage(10.0)
		print(health.current_health)
