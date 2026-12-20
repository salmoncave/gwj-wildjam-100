class_name Player extends Node3D

signal player_died
signal current_health_changed(new_health: int)
signal max_health_changed(new_max_health: int)

const HITFLASH_TINT_COLOR := Color(1.0, 0.0, 0.0, 0.50)
const INVULN_TINT_COLOR := Color(1.0, 1.0, 1.0, 0.294)

const GLOVE_BASE_COLOR := Color(0.527, 0.0, 0.0, 1.0)
const GLOVE_FLASH_COLOR := Color(1.0, 1.0, 1.0, 1.0)

const ATTACK_MOVE_SPEED_MULTIPLIER: float = 0.50

@export_group("Movement")
@export var move_speed: float = 10.0
@export var move_speed_dash_multiplier: float = 5.0

@export var y_clamp_ud_meters: float = 10.0:
	set(value):
		static_y_clamp_ud_meters = value
		y_clamp_ud_meters = value

@export var _speed_rotation_degrees: float = 5.0
@export var rotation_speed_dash_multiplier: float = 10.0
@export var projectile_speed: float = 100.0

@export_group("Ref")
@export var vfx_hit: PackedScene
@export var player_pivot: PlayerPivot

@export_group("SFX")
@export var sfx_planet_shake: AudioStream
@export var sfx_hit_planet: AudioStream
@export var sfx_dash: AudioStream
@export var sfx_took_damage: AudioStream
@export var sfx_died: AudioStream
@export var sfx_punch: AudioStream

var taking_stagger: bool = false

var planet: Planet
var default_speed_rotation: float
var default_speed_move: float
var dash_speed_rotation: float
var dash_speed_move: float
var can_dash: bool = true

var current_health: int = 5:
	set(value):
		current_health = value
		current_health_changed.emit(value)
		if value <= 0 and not dead:
			_died()

var max_health: int = 5:
	set(value):
		max_health = value
		max_health_changed.emit(value)

var dash_invulnerable: bool = false
var hit_invulnerable: bool = false

var can_shoot: bool = true
var is_punching: bool = false
var punch_id: int = 0
var glove_tween: Tween
var staggers_taken: int = 0

var is_level_active: bool = false
var dead: bool = false

static var static_y_clamp_ud_meters: float

@onready var player_mesh: MeshInstance3D = %PlayerMesh
@onready var fight_gui: FightGUI = %FightGUI
@onready var player_camera: PlayerCamera = %PlayerCamera

@onready var projectile: InstancePlaceholder = %Projectile

@onready var dash_cooldown_timer: Timer = %DashCooldownTimer
@onready var dash_timer: Timer = %DashTimer
@onready var animation_player: AnimationPlayer = %AnimationPlayer

@onready var glove_l_marker_3d: Marker3D = %GloveLMarker3D
@onready var glove_r_marker_3d: Marker3D = %GloveRMarker3D
@onready var dash_gui_timer: Timer = %DashGuiTimer

@onready var boxing_glove_l: MeshInstance3D = %BoxingGloveL
@onready var boxing_glove_r: MeshInstance3D = %BoxingGloveR
@onready var collision_shape_3d: CollisionShape3D = %CollisionShape3D

func _ready() -> void:
	current_health = max_health
	
	SignalBus.level_started.connect(
		_level_active
	)
	SignalBus.level_ended.connect(
		_level_inactive
	)
	SignalBus.level_resumed.connect(
		_level_active
	)
	SignalBus.level_paused.connect(
		_level_inactive.bind(false)
	)

func _physics_process(delta: float) -> void:
	if dead:
		return
	
	if not is_level_active:
		return
	
	if not dash_cooldown_timer.is_stopped():
		fight_gui.dash_progress_bar.value = (
		fight_gui.dash_progress_bar.max_value - dash_cooldown_timer.time_left
		)
	
	if planet:
		player_mesh.look_at(planet.global_position, Vector3(0, 1, 0), true)
	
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
	#elif Input.is_action_just_released("shoot"):
		#fight_gui.toggle_grey_out_dash_indicator(false)
	if planet.stagger_active and Input.is_action_just_pressed("shoot"):
		_take_stagger()

func load_player_movement() -> void:
	default_speed_rotation = _speed_rotation_degrees
	dash_speed_rotation = default_speed_rotation * rotation_speed_dash_multiplier
	
	default_speed_move = move_speed
	dash_speed_move = default_speed_move * move_speed_dash_multiplier

func hit_player() -> void:
	if dash_invulnerable or hit_invulnerable:
		return
	
	_take_damage()

#region damage methods
func _take_damage() -> void:
	AudioManager.spawn_sound_emitter(sfx_took_damage, null, -6.0)
	var vfx := vfx_hit.instantiate() as GPUParticles3D
	add_child(vfx)
	vfx.finished.connect(vfx.queue_free)
	vfx.emitting = true
	current_health -= 1
	
	if current_health <= 0:
		return
	
	hit_invulnerable = true
	await _tween_hitflash().finished
	await _tween_invulnerability_flash(0.33, 3).finished
	hit_invulnerable = false

func _tween_hitflash() -> Tween:
	return _tween_flash(HITFLASH_TINT_COLOR, 0.25)

func _tween_invulnerability_flash(total_duration: float, _loops: int = 0) -> Tween:
	return _tween_flash(INVULN_TINT_COLOR, total_duration, _loops)

func _tween_flash(flash_color: Color, total_duration: float, _loops: int = 0) -> Tween:
	var tween := create_tween()
	var mesh := player_mesh.mesh
	var nodepath := "material:albedo_color"
	var half_duration := total_duration * 0.5
	
	if _loops > 0:
		tween.set_loops(_loops)
	
	tween.tween_property(mesh, nodepath, flash_color, half_duration)
	tween.tween_property(mesh, nodepath, Color.WHITE, half_duration)
	
	return tween
#endregion

func _tween_fist_flash() -> void:
	glove_tween = create_tween()
	var glove_l := boxing_glove_l
	var glove_r := boxing_glove_r
	var nodepath := "surface_material_override/0:albedo_color"
	var tween_duration := 0.25
	
	glove_tween.set_loops()
	glove_tween.tween_property(glove_l, nodepath, GLOVE_FLASH_COLOR, tween_duration)
	glove_tween.parallel().tween_property(glove_r, nodepath, GLOVE_FLASH_COLOR, tween_duration)
	
	glove_tween.tween_property(glove_l, nodepath, GLOVE_BASE_COLOR, tween_duration)
	glove_tween.parallel().tween_property(glove_r, nodepath, GLOVE_BASE_COLOR, tween_duration)

func _kill_glove_flash_tween() -> void:
	if glove_tween and glove_tween.is_running():
		glove_tween.kill()
	
	boxing_glove_l.get_surface_override_material(0).albedo_color = GLOVE_BASE_COLOR
	boxing_glove_l.get_surface_override_material(0).albedo_color = GLOVE_BASE_COLOR

func _take_stagger() -> void:
	SignalBus.pausing_disable_toggled.emit(true)
	staggers_taken += 1
	
	var previous_y := global_position.y
	var previous_height_follow_offset := player_camera.height_follow_offset_y
	var previous_camera_x_pos := player_camera.position.x
	var previous_pivot_dist := player_pivot.pivot_dist_meters
	var previous_animation_player_speed_scale := animation_player.speed_scale
	
	_kill_glove_flash_tween()
	taking_stagger = true
	SignalBus.stagger_taken.emit()
	fight_gui.toggle_planet_gui_visibility(false)
	
	if planet.active_weakspot:
		planet.active_weakspot.visible = false
	
	var planet_mesh_radius: float = planet.planet_mesh.mesh.radius
	var radius_offset: float = 5.0
	var tween_duration: float = 1.0
	
	fight_gui.tween_black_bars(tween_duration, true)
	fight_gui.tween_temporary_speed_lines(1.5, true, false)
	#player_camera.follow_node = null
	
	var pos_tween := create_tween()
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
	
	fight_gui.toggle_planet_gui_visibility(true, true)
	animation_player.speed_scale = 2.5
	animation_player.play("rush_combo")
	await animation_player.animation_finished
	#move to animated method that shakes on hit
	#planet.perform_screen_shakes(5, 0.25)
	#for i in range(5):
		#_perform_stagger_hit()
		#await get_tree().create_timer(0.5).timeout
	#player_camera.perform_screen_shakes(6, 0.75)
	
	#AFTER STAGGER
	fight_gui.tween_temporary_speed_lines(1.5, false)
	fight_gui.tween_black_bars(tween_duration, false)
	
	pos_tween = create_tween()
	pos_tween.set_parallel(true)
	
	pos_tween.tween_property(
		self, "position:y", previous_y, tween_duration
	)
	pos_tween.tween_property(
		player_pivot, "pivot_dist_meters", previous_pivot_dist, tween_duration
		)
	pos_tween.tween_property(
		player_camera, "height_follow_offset_y", previous_height_follow_offset, tween_duration
	)
	pos_tween.tween_property(
		player_camera, "position:x", previous_camera_x_pos, tween_duration
	)
	
	planet.reset_stagger()
	await pos_tween.finished
	
	if planet.active_weakspot:
		planet.active_weakspot.visible = true
	
	animation_player.speed_scale = previous_animation_player_speed_scale
	animation_player.play("idle_fist_float")
	fight_gui.toggle_planet_gui_visibility(true)
	##very last step
	taking_stagger = false
	SignalBus.stagger_complete.emit()
	SignalBus.pausing_disable_toggled.emit(false)

func _perform_stagger_hit() -> void:
	planet.take_percentage_health_damage(0.08)
	AudioManager.spawn_sound_emitter(sfx_hit_planet, self.global_position, -10.0)
	AudioManager.spawn_sound_emitter(sfx_planet_shake, Vector3.ZERO)
	

#region dash methods
func _start_dash() -> void:
	if can_dash and not is_punching:
		fight_gui.toggle_grey_out_dash_indicator(true)
		can_dash = false
		dash_invulnerable = true
		collision_shape_3d.disabled = true
		_dash()

func _dash() -> void:
	AudioManager.spawn_sound_emitter(sfx_dash, null, -12.0, 1.1, 1.2)
	fight_gui.tween_temporary_speed_lines(0.15)
	_speed_rotation_degrees = dash_speed_rotation
	move_speed = dash_speed_move
	dash_cooldown_timer.start()
	dash_timer.start()

func _on_dash_cooldown_timer_timeout() -> void:
	if not is_punching:
		fight_gui.toggle_grey_out_dash_indicator(false)
	can_dash = true

func _on_dash_timer_timeout() -> void:
	_speed_rotation_degrees = default_speed_rotation
	move_speed = default_speed_move
	dash_invulnerable = false
	collision_shape_3d.disabled = false
	_tween_invulnerability_flash(0.1, 0)
	fight_gui.tween_temporary_speed_lines(0.15, false)
#endregion

#region shooting methods
func _shoot() -> void:
	if can_shoot:
		move_speed = default_speed_move * ATTACK_MOVE_SPEED_MULTIPLIER
		_speed_rotation_degrees = default_speed_rotation * ATTACK_MOVE_SPEED_MULTIPLIER
		
		_spawn_projectile()
		
		fight_gui.toggle_grey_out_dash_indicator(true)
		can_shoot = false
		is_punching = true
		
		if punch_id == 0:
			punch_id = 1
			animation_player.play("fist_punch_right")
			
		else:
			punch_id = 0
			animation_player.play("fist_punch_left")
			
		
		#shoot_cooldown_timer.start()
		await animation_player.animation_finished
		
		_speed_rotation_degrees = default_speed_rotation
		move_speed = default_speed_move
		
		can_shoot = true
		is_punching = false
		dash_gui_timer.start()
		animation_player.play("idle_fist_float")

func _spawn_projectile() -> Projectile:
	var new_projectile := projectile.create_instance() as PlayerProjectile
	new_projectile.speed = projectile_speed
	new_projectile.target = planet
	#new_projectile.reparent(get_tree().root)
	return new_projectile
#endregion

func _died():
	AudioManager.spawn_sound_emitter(sfx_died, null, -5.0)
	player_mesh.visible = false
	boxing_glove_l.visible = false
	boxing_glove_r.visible = false
	dead = true
	player_died.emit()
	SignalBus.level_ended.emit(false)

func _level_active() -> void:
	dash_cooldown_timer.paused = false
	is_level_active = true
	collision_shape_3d.disabled = false

func _level_inactive(_did_win: bool) -> void:
	dash_cooldown_timer.paused = true
	is_level_active = false
	collision_shape_3d.disabled = true

func _on_planet_stagger_reached() -> void:
	_tween_fist_flash()

func _on_dash_gui_timer_timeout() -> void:
	if not is_punching:
		fight_gui.toggle_grey_out_dash_indicator(false)
