class_name Player extends Node3D

@export_group("Movement")
@export var move_speed: float = 10.0
@export var move_speed_dash_multiplier: float = 5.0
@export var y_clamp_ud_meters: float = 10.0

@export var _speed_rotation_degrees: float = 5.0
@export var rotation_speed_dash_multiplier: float = 10.0

@export_group("Ref")
@export var planet: Planet
@export var player_pivot: PlayerPivot


var taking_stagger: bool = false
var default_speed_rotation: float
var default_speed_move: float
var dash_speed_rotation: float
var dash_speed_move: float
var can_dash: bool = true
#var is_dashing: bool = false

#Should move around like you are actually revolving around the planet you are fighting
#
#Camera should stay fixed, focused on the planet at all times. Either first or third person.
@onready var player_mesh: MeshInstance3D = %PlayerMesh

@onready var projectile: InstancePlaceholder = %Projectile
@onready var shoot_cooldown_timer: Timer = %ShootCooldownTimer
@onready var dash_cooldown_timer: Timer = %DashCooldownTimer
@onready var fight_gui: FightGUI = %FightGUI
@onready var player_camera: PlayerCamera = %PlayerCamera
@onready var dash_timer: Timer = %DashTimer

func _ready() -> void:
	default_speed_rotation = _speed_rotation_degrees
	dash_speed_rotation = default_speed_rotation * rotation_speed_dash_multiplier
	
	default_speed_move = move_speed
	dash_speed_move = default_speed_move * move_speed_dash_multiplier

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("debug_00"):
		_take_stagger()
	
	if taking_stagger:
		return
	
	if Input.is_action_just_pressed("dash"):
		_start_dash()
	
	var input_ud := Input.get_axis("down", "up")
	position.y = clampf(position.y + (input_ud * move_speed * delta), -y_clamp_ud_meters, y_clamp_ud_meters)
	
	var input_rot_y := Input.get_axis("left", "right")
	player_pivot.rotation_degrees.y = wrapf(
		player_pivot.rotation_degrees.y + _speed_rotation_degrees * input_rot_y * delta, 0.0, 360.0
		)
	
	if Input.is_action_pressed("shoot"):
		if not planet.stagger_active:
			_shoot()
	if planet.stagger_active and Input.is_action_just_pressed("shoot"):
		_take_stagger()

func take_damage(damage: float) -> void:
	pass

func _take_stagger() -> void:
	taking_stagger = true
	fight_gui.vis_root.visible = false
	if planet.active_weakspot:
		planet.active_weakspot.visible = false
	
	var planet_mesh_radius: float = planet.planet_mesh.mesh.radius
	var radius_offset: float = 5.0
	var tween_duration: float = 1.0
	
	var pos_tween := create_tween()
	
	fight_gui.tween_black_bars(tween_duration, 1.0)
	fight_gui.tween_temporary_speed_lines(5.0, tween_duration, tween_duration)
	#player_camera.follow_node = null
	
	pos_tween.set_parallel(true)
	pos_tween.tween_property(
		self, "position:y", 0.0, tween_duration
	)
	pos_tween.tween_property(
		player_pivot, "pivot_dist_meters", planet_mesh_radius + radius_offset, tween_duration
		)
	pos_tween.tween_property(
		player_camera, "height_follow_offset_y", 0.0, tween_duration
	)
	pos_tween.tween_property(
		player_camera, "position:x", 5.0, tween_duration
	)
	
	await pos_tween.finished
	player_camera.perform_screen_shakes(6, 0.75)
	
	##very last step
	planet.reset_stagger()

func _start_dash() -> void:
	if can_dash:
		can_dash = false
		_dash()

func _dash() -> void:
	fight_gui.tween_temporary_speed_lines(0.15, 0.1, 0.1)
	_speed_rotation_degrees = dash_speed_rotation
	move_speed = dash_speed_move
	
	dash_cooldown_timer.start()
	dash_timer.start()

func _shoot() -> void:
	if shoot_cooldown_timer.is_stopped():
		_spawn_projectile()
		shoot_cooldown_timer.start()

func _spawn_projectile() -> Projectile:
	var new_projectile := projectile.create_instance() as PlayerProjectile
	new_projectile.target = planet
	new_projectile.reparent(get_tree().root)
	new_projectile.timer.start(10.0)
	return new_projectile

func _on_dash_cooldown_timer_timeout() -> void:
	can_dash = true

func _on_dash_timer_timeout() -> void:
	_speed_rotation_degrees = default_speed_rotation
	move_speed = default_speed_move
