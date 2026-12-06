class_name PlayerController

extends CharacterBody2D


@onready var hurtbox: HurtboxComponent = $Hurtbox
@onready var player_sprite: Sprite2D = $Tile0096


@onready var health: HealthComponent = $Health

@export var move_speed: float = 180.0

@onready var sprite_2d: Sprite2D = $WeaponPivot/Sprite2D
@onready var weapon_pivot: Node2D = $WeaponPivot
var _last_good_pos := Vector2.ZERO



@onready var attack_hitbox: HitboxComponent = $WeaponPivot/AttackHitbox
@onready var attack_shape: CollisionShape2D = $WeaponPivot/AttackHitbox/CollisionShape2D

@export var attack_duration: float = 0.12
@export var attack_cooldown:float = 0.35

var _attack_cd := 0.0
var _sword_base_rot := 0.0

@export var  dash_speed: float = 520.0
@export var dash_duration: float = 0.14

var _is_dashing := false 
var _dash_timer := 0.0
var _dash_dir := Vector2.RIGHT

var invulnerable := false

const DAGGER := preload("res://Scripts/dagger.gd")

@export var throw_cooldown: float = 1.1
var _throw_cd := 0.0

var _dash_cd_timer := 0.0
@export var dash_cooldown: float = 0.6




var _base_sprite_scale := Vector2.ONE
var _bob_time := 0.0
var _step := 0

func _physics_process(delta: float) -> void:
	_update_aim()
	_update_dash(delta)
	_update_attack(delta)
	_update_throw(delta)
	_update_body_juice(delta, _get_move_input().length() > 0.1)
	
	if _is_dashing:
		velocity = _dash_dir * dash_speed
	else:
		velocity = _get_move_input() * move_speed
	
	if not _finite(velocity):
		velocity = Vector2.ZERO
	move_and_slide()
	
	if _finite(global_position):
		_last_good_pos = global_position
	else:
		global_position = _last_good_pos
		velocity = Vector2.ZERO

func _ready() -> void:
	GameData.apply_to_player(self)
	_last_good_pos = global_position
	add_to_group("player")
	attack_hitbox.source_node = self
	attack_hitbox.monitorable = true
	attack_shape.disabled = true
	_sword_base_rot = sprite_2d.rotation
	hurtbox.hurt.connect(_on_hurt)
	health.died.connect(_on_died)



func _on_hurt(_amount: float, _source) -> void:
	Audio.play(&"hurt")
	DamageNumber.spawn(get_tree().current_scene,global_position, _amount, Color(1,0.9,0.3))
	hurtbox.invulnerable = true
	player_sprite.modulate = Color(1,0.4,0.4)
	var cam := get_viewport().get_camera_2d()
	if cam and cam.has_method("add_trauma"):
		cam.add_trauma(0.4)
	await  get_tree().create_timer(0.5).timeout
	player_sprite.modulate = Color.WHITE
	if not _is_dashing:
		hurtbox.invulnerable = false


func _on_died()-> void:
	set_physics_process(false)
	hide()
	var spawner = get_tree().current_scene.get_node_or_null("WaveSpawner")
	var wave: int = spawner.wave if spawner else  0
	await  get_tree().create_timer(0.6).timeout
	get_tree().current_scene.get_node("DeathScreen").show_death(wave)
	
func _get_move_input() -> Vector2:
	var v:= Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	)
	
	return v.normalized() if v.length() >  1.0 else v


func _update_aim()-> void:
	var to_mouse := get_global_mouse_position() - global_position
	weapon_pivot.rotation = to_mouse.angle()
	if absf(to_mouse.x) > 4.0:
		sprite_2d.flip_h = to_mouse.x < 0.0

func _finite(v : Vector2 )-> bool:
	return is_finite(v.x) and is_finite(v.y)



func _start_dash() -> void:
	var input := _get_move_input()
	
	if input.length() > 0.1:
		_dash_dir = input.normalized()
	else:
		var to_mouse := get_global_mouse_position() - global_position
		_dash_dir = to_mouse.normalized() if to_mouse.length() > 0.01 else Vector2.RIGHT
	_is_dashing = true
	Audio.play(&"dash")
	_dash_timer = dash_duration
	hurtbox.invulnerable = true
	invulnerable = true
	sprite_2d.modulate = Color(0.7,0.9 , 1)
	player_sprite.modulate = Color(0.7,0.9 , 1)
			

func _end_dash() -> void:
	_is_dashing  = false 
	invulnerable = false 
	sprite_2d.modulate = Color.WHITE
	player_sprite.modulate = Color.WHITE
	hurtbox.invulnerable = false
	_dash_cd_timer = dash_cooldown

	
func _update_dash(delta: float)-> void:
	if _dash_cd_timer > 0.0:
		_dash_cd_timer -= delta
	if _is_dashing:
		_dash_timer -= delta 
		if _dash_timer <= 0.0:
			_end_dash()
		return
	
	if Input.is_action_just_pressed("dash") and _dash_cd_timer <= 0.0:
		_start_dash()

func get_dash_ratio()-> float:
	if dash_cooldown <= 0.0:
		return 1.0
	return clamp(1.0 - _dash_cd_timer / dash_cooldown, 0.0 , 1.0)


func _update_body_juice(delta: float, moving: bool)-> void:
	if _is_dashing:
		return
	var freq := 13.0 if moving else 3.0
	var amp := 1.6 if moving else 0.8
	_bob_time += delta*freq
	player_sprite.position.y = sin(_bob_time) * amp
	var s := int(_bob_time / PI)
	if moving and s != _step:
		Audio.play(&"step")
	_step = s
	
func _update_attack(delta: float)-> void:
	if _attack_cd > 0.0:
		_attack_cd -= delta
		return
	if Input.is_action_just_pressed("quick_attack"):
		_do_attack()

func _do_attack() -> void:
	_attack_cd = attack_cooldown
	Audio.play(&"swing")
	attack_shape.set_deferred("disabled", false)
	var tw := create_tween()
	sprite_2d.rotation = _sword_base_rot - 0.8
	tw.tween_property(sprite_2d, "rotation", _sword_base_rot + 0.8, attack_duration)
	tw.tween_property(sprite_2d, "rotation", _sword_base_rot, 0.08)
	await get_tree().create_timer(attack_duration).timeout
	attack_shape.set_deferred("disabled", true)


func _update_throw(delta: float) -> void:
	if _throw_cd > 0.0:
		_throw_cd -= delta
		return
	if GameData.daggers and Input.is_action_just_pressed("heavy_attack"):
		_throw()

func _throw() -> void:
	_throw_cd = throw_cooldown
	Audio.play(&"swing")
	var dir := (get_global_mouse_position() - global_position).normalized()
	if dir == Vector2.ZERO:
		dir = Vector2.RIGHT
	for a in [-0.15, 0.0, 0.15]:
		var d := DAGGER.new()
		d.global_position = global_position
		d.velocity = dir.rotated(a) * 480.0
		d.damage = attack_hitbox.damage * 0.6
		d.source_node = self
		get_tree().current_scene.add_child(d)

func get_throw_ratio() -> float:
	return clamp(1.0 - _throw_cd / throw_cooldown, 0.0, 1.0)
