class_name Planet extends Node3D

#region
signal planet_destroyed

signal stagger_reached
signal stagger_reset

signal stagger_health_changed(new_stagger_health: int)
signal max_stagger_health_changed(new_max_stagger_health: int)
signal current_health_changed(new_current_health: int)
signal max_health_changed(new_max_health: int)
#endregion

@export_group("Noise")
@export var noise_speed_shake: float = 2.0
@export var noise_shake_strength: float = 2.0
@export var shake_decay_rate: float = 20.0

var active_weakspot: WeakspotArea = null
var stagger_active: bool = false

#region Noise
var noise: FastNoiseLite
var rand := RandomNumberGenerator.new()

var noise_i: float = 0.0
var shake_strength: float = 0.0
#endregion

var destroyed: bool = false

@onready var weakspot_area: InstancePlaceholder = %WeakspotArea
@onready var weakspot_pivot: Node3D = %WeakspotPivot

@onready var vfx_weakpoint_destroyed: InstancePlaceholder = %VfxWeakpointDestroyed
@onready var vfx_hit: InstancePlaceholder = %VfxHit
@onready var attack_pattern_animation_player: AnimationPlayer = %AttackPatternAnimationPlayer

#region Health Properties
##Counts down to zero
var _current_health: int = 100:
	set(value):
		_current_health = value
		current_health_changed.emit(_current_health)
		
		if _current_health <= 0:
			_planet_destroyed()

var _max_health: int = 100:
	set(value):
		_max_health = value
		max_health_changed.emit(_max_health)

##Counts up to [_stagger_max_health]
var _current_stagger_health: int = 0:
	set(value):
		_current_stagger_health = value
		stagger_health_changed.emit(_current_stagger_health)
		
		if _current_stagger_health >= _stagger_max_health and not stagger_active:
			SignalBus.stagger_ready.emit()
			stagger_reached.emit()
			stagger_active = true

var _stagger_max_health: int = 100:
	set(value):
		_stagger_max_health = value
		max_stagger_health_changed.emit(_stagger_max_health)
#endregion

@onready var planet_mesh: MeshInstance3D = %PlanetMesh

func _ready() -> void:
	_spawn_weakpoint()
	_setup_noise()
	SignalBus.level_ended.connect(
		func(_did_win): attack_pattern_animation_player.stop()
	)

func _process(delta: float) -> void:
	shake_strength = lerp(shake_strength, 0.0, shake_decay_rate * delta)
	
	var offset := _get_noise_offset(delta)
	planet_mesh.position = offset

func _physics_process(_delta: float) -> void:
	#if Input.is_action_just_pressed("debug_01"):
		#_planet_destroyed()
	pass

func perform_screen_shakes(num_times: int, delay_seconds: float) -> void:
	for i in range(num_times):
		_start_shake()
		
		await get_tree().create_timer(delay_seconds).timeout

func _setup_noise() -> void:
	rand.randomize()
	noise = FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.seed = rand.randi()

func _start_shake() -> void:
	noise.seed = rand.randi()
	shake_strength = noise_shake_strength

func _get_noise_offset(delta: float) -> Vector3:
	noise_i += delta * noise_speed_shake
	
	return Vector3(
		noise.get_noise_2d(1, noise_i) * shake_strength,
		noise.get_noise_2d(10, noise_i) * shake_strength,
		noise.get_noise_2d(100, noise_i) * shake_strength,
	)
	


#region Health Methods
func take_percentage_health_damage(percentage: float) -> void:
	var percentage_health := int(percentage * _max_health)
	#take_damage(percentage_health, 0)
	
	_current_health = clampi(_current_health - percentage_health, 1, _max_health)
	_start_shake()

func take_damage(damage: int, stagger_damage: int, _collision_position: Vector3 = Vector3.ZERO) -> void:
	_current_health -= damage
	_current_stagger_health += stagger_damage
	if not _collision_position == Vector3.ZERO:
		_spawn_hit_vfx(_collision_position)
	_start_shake()

func _planet_destroyed() -> void:
	if not destroyed:
		destroyed = true
		planet_destroyed.emit()
		SignalBus.level_ended.emit(true)

func _spawn_hit_vfx(collision_position: Vector3) -> void:
	var hit_vfx := vfx_hit.create_instance() as GPUParticles3D
	hit_vfx.global_position = collision_position
	hit_vfx.finished.connect(
		hit_vfx.queue_free
	)
	hit_vfx.emitting = true

func reset_stagger() -> void:
	_current_stagger_health = 0
	stagger_active = false
	stagger_reset.emit()

func spawn_new_weakpoint() -> void:
	if not active_weakspot:
		_spawn_weakpoint()

func consume_weakpoint() -> void:
	var vfx := vfx_weakpoint_destroyed.create_instance() as GPUParticles3D
	vfx.global_position = active_weakspot.weakspot_background.global_position
	vfx.global_rotation = active_weakspot.weakspot_background.global_rotation
	vfx.finished.connect(
		vfx.queue_free)
	
	vfx.emitting = true
	
	active_weakspot.queue_free()
	active_weakspot = null
	
	await get_tree().create_timer(0.5).timeout
	spawn_new_weakpoint()

func _spawn_weakpoint() -> void:
	var planet_mesh_radius := planet_mesh.mesh.radius as float
	var new_weakspot_instance := weakspot_area.create_instance() as WeakspotArea
	
	new_weakspot_instance.resize_for_planet(planet_mesh_radius)
	
	new_weakspot_instance.weakpoint_broken.connect(
		_on_weakspot_area_weakpoint_broken
	)
	
	var rand_rotation_z := randf_range(-15.0, 15.0)
	var rand_rotation_y := randf_range(0.0, 360.0)
	
	active_weakspot = new_weakspot_instance
	
	new_weakspot_instance.position.x = planet_mesh_radius + 1.0
	weakspot_pivot.rotation_degrees.z = rand_rotation_z
	weakspot_pivot.rotation_degrees.y = rand_rotation_y
#endregion

func _on_signal_bus_level_started() -> void:
	pass

func _on_weakspot_area_weakpoint_broken() -> void:
	_current_stagger_health += PlayerProjectile.STAGGER_DAMAGE_WEAKSPOT
	_start_shake()
	consume_weakpoint()
