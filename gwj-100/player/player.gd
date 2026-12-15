class_name Player extends Node3D

@export var move_speed: float = 10.0
@export var y_clamp_ud_meters: float = 10.0
@export var projectile_target: Node3D

#Should move around like you are actually revolving around the planet you are fighting
#
#Camera should stay fixed, focused on the planet at all times. Either first or third person.
@onready var player_mesh: MeshInstance3D = %PlayerMesh

@onready var projectile: InstancePlaceholder = %Projectile
@onready var shoot_cooldown_timer: Timer = %ShootCooldownTimer
@onready var dash_cooldown_timer: Timer = %DashCooldownTimer


func _physics_process(delta: float) -> void:
	var input_ud := Input.get_axis("down", "up")
	
	position.y = clampf(position.y + (input_ud * move_speed * delta), -y_clamp_ud_meters, y_clamp_ud_meters)
	
	if Input.is_action_pressed("shoot"):
		_shoot()

func take_damage(damage: float) -> void:
	pass

func _shoot() -> void:
	if shoot_cooldown_timer.is_stopped():
		_spawn_projectile()
		shoot_cooldown_timer.start()

func _spawn_projectile() -> Projectile:
	var new_projectile := projectile.create_instance() as PlayerProjectile
	new_projectile.target = projectile_target
	new_projectile.reparent(get_tree().root)
	new_projectile.timer.start(10.0)
	return new_projectile
