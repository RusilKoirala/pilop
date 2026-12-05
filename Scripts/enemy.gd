class_name Enemy

extends CharacterBody2D

@export var speed: float = 70.0
@export var knockback_friction: float = 900.0

@onready var health: HealthComponent = $Health
@onready var hurtbox: HurtboxComponent = $Hurtbox
@onready var sprite: Sprite2D = $Sprite2D
@onready var contact_hitbox: HitboxComponent = $ContactHitbox



const PICKUP := preload("res://Scences/health_pickup.tscn")

@export var drop_chance: float = 0.25

var target: Node2D
var _knockback := Vector2.ZERO



func _ready()-> void:
	add_to_group("enemies")
	target = get_tree().get_first_node_in_group("player")
	contact_hitbox.source_node = self
	hurtbox.hurt.connect(_on_hurt)
	health.died.connect(_on_died)

func _physics_process(delta: float) -> void:
	var chase := Vector2.ZERO
	if is_instance_valid(target):
		chase = global_position.direction_to(target.global_position)* speed
		sprite.flip_h = target.global_position.x < global_position.x 
	_knockback = _knockback.move_toward(Vector2.ZERO, knockback_friction * delta)
	velocity = chase + _knockback
	move_and_slide()
		
func _on_hurt(_amount: float, source)-> void:
	if source is Node2D:
		_knockback = source.global_position.direction_to(global_position)* 250.0
	sprite.modulate = Color(3,3,3)
	DamageNumber.spawn(get_tree().current_scene,global_position, _amount, Color(1,0.9,0.3))
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.12)


func _on_died() -> void:
	if randf() < drop_chance:
		var p := PICKUP.instantiate()
		p.global_position = global_position
		get_tree().current_scene.add_child.call_deferred(p)
	queue_free()
