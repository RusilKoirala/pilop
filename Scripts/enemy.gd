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
@export var gold_value: int = 1
@export var separation: float = 40.0
@export var knockback_mult: float = 1.0

var elite := false

var target: Node2D
var _knockback := Vector2.ZERO



func _ready()-> void:
	add_to_group("enemies")
	target = get_tree().get_first_node_in_group("player")
	contact_hitbox.source_node = self
	hurtbox.hurt.connect(_on_hurt)
	health.died.connect(_on_died)

func _physics_process(delta: float) -> void:
	var move := Vector2.ZERO
	if is_instance_valid(target):
		move = _get_move(delta)
		sprite.flip_h = target.global_position.x < global_position.x
	_knockback = _knockback.move_toward(Vector2.ZERO, knockback_friction * delta)
	velocity = move + _push_away() + _knockback
	move_and_slide()


func _get_move(_delta: float) -> Vector2:
	return global_position.direction_to(target.global_position) * speed


func _push_away() -> Vector2:
	var push := Vector2.ZERO
	for e in get_tree().get_nodes_in_group("enemies"):
		if e == self:
			continue
		var d: Vector2 = global_position - e.global_position
		var dist := d.length()
		if dist > 0.01 and dist < separation:
			push += d / dist * (separation - dist)
	return push * 3.0

func _on_hurt(_amount: float, source)-> void:
	if source is Node2D:
		_knockback = source.global_position.direction_to(global_position)* 250.0 * knockback_mult
	sprite.modulate = Color(3,3,3)
	Audio.play(&"hit")
	DamageNumber.spawn(get_tree().current_scene,global_position, _amount, Color(1,0.9,0.3))
	create_tween().tween_property(sprite, "modulate", Color.WHITE, 0.12)

func make_elite() -> void:
	elite = true
	scale *= 1.35
	modulate = Color(1.6, 0.75, 1.7)
	speed *= 1.25
	gold_value *= 4
	drop_chance = 0.6
	knockback_mult = 0.5
	health.set_max_health(health.max_health * 2.5)


# just kill him and give coinnnn
func _on_died() -> void:
	GameData.add_gold(gold_value)
	Audio.play(&"kill")
	Audio.play(&"coin")
	if randf() < drop_chance:
		var p := PICKUP.instantiate()
		p.global_position = global_position
		get_tree().current_scene.add_child.call_deferred(p)
	queue_free()
