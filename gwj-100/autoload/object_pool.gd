extends Node3D

const PLANET_PROJECTILE := preload("uid://blppkr4dyrdpo")

#@onready var planet_projectile_instance: InstancePlaceholder = %Projectile

#Currently hiding in the middle of the planet
var _pool_spawn_position := Vector3(0.0, 0.0, 0.0)

var _pool: Array[PlanetProjectile] = []
var _active_pool: Array[PlanetProjectile] = []

var _pool_size: int = 10000

func _ready() -> void:
	_spawn_initial_pool(_pool_size)
	
	SignalBus.stagger_taken.connect(
		_on_signal_bus_stagger_taken
	)
	SignalBus.level_paused.connect(
		_on_level_paused
	)
	SignalBus.level_resumed.connect(
		_on_level_resumed
	)
	SignalBus.level_ended.connect(
		_on_level_ended
	)
	SignalBus.level_started.connect(
		_return_all_projectiles_to_pool
	)
	SignalBus.level_quit.connect(
		_return_all_projectiles_to_pool
	)

func _physics_process(_delta: float) -> void:
	#print(_active_pool.size())
	pass

func request_projectile_from_pool(_lifetime_seconds: float = 10.0) -> PlanetProjectile:
	var projectile: PlanetProjectile
	#Check to see if pool is empty before popping back (fastest)
	if not _pool.is_empty():
		projectile = _pool.pop_back()
		_active_pool.append(projectile)
	#Code that executes when pool is empty, requires recycling the oldest
	#projectile in the active pool
	else:
		push_warning("Ran out of object pool elements, consider increasing object pool size")
	
	_enable_projectile(projectile, _lifetime_seconds)
	
	return projectile

func _spawn_initial_pool(pool_size: int) -> void:
	for i in range(pool_size):
		var planet_projectile := PLANET_PROJECTILE.instantiate() as PlanetProjectile
		
		add_child(planet_projectile)
		_reset_projectile(planet_projectile)
		
		planet_projectile.projectile_timed_out_or_collided.connect(
			_on_projectile_timed_out_or_collided
			)
		
		_pool.append(planet_projectile)
	

func _on_projectile_timed_out_or_collided(projectile: PlanetProjectile) -> void:
	_return_projectile_to_pool(projectile)

func _enable_projectile(projectile: PlanetProjectile, _lifetime_seconds: float = 10.0) -> void:
	projectile.lifetime_seconds = _lifetime_seconds
	projectile.collision_shape_3d.disabled = false
	
	projectile.visible = true
	
	#projectile.process_mode = Node.PROCESS_MODE_INHERIT
	_toggle_process_mode.call_deferred(projectile, true)

func _return_projectile_to_pool(projectile: PlanetProjectile) -> void:
	if _active_pool.has(projectile):
		_reset_projectile(projectile)
		_active_pool.erase(projectile)
		_pool.append(projectile)

func _return_all_projectiles_to_pool() -> void:
	var _active_pool_dupe: Array[PlanetProjectile] = _active_pool.duplicate()
	for projectile in _active_pool_dupe:
		projectile.projectile_timed_out_or_collided.emit(projectile)
		_return_projectile_to_pool(projectile)

#Resets back to base state without collision or visuals
func _reset_projectile(projectile: PlanetProjectile) -> void:
	#Hide Visuals
	projectile.visible = false
	#Turn off physics process
	_toggle_process_mode.call_deferred(projectile, false)
	#projectile.process_mode = Node.PROCESS_MODE_DISABLED
	#Disable Collision
	projectile.collision_shape_3d.disabled = true
	#Reset Position
	projectile.global_position= _pool_spawn_position
	projectile.position = Vector3.ZERO
	#Reset Timing
	projectile.elapsed_time = 0.0
	projectile.lifetime_seconds = 0.0
	#Resetting all the regular properties
	projectile.speed = 0.0
	projectile.rotation_degrees = Vector3.ZERO
	projectile.mesh_instance_3d.global_position = Vector3.ZERO
	projectile.mesh_instance_3d.rotation_degrees = Vector3.ZERO

func _toggle_process_mode(node: Node, toggle: bool) -> void:
	if toggle:
		node.process_mode = Node.PROCESS_MODE_INHERIT
	else:
		node.process_mode = Node.PROCESS_MODE_DISABLED

func _on_signal_bus_stagger_taken() -> void:
	_return_all_projectiles_to_pool()

func _on_level_ended(_did_win: bool) -> void:
	for projectile in _active_pool:
		_toggle_process_mode.call_deferred(projectile, false)
	
	_return_all_projectiles_to_pool()

func _on_level_paused() -> void:
	for projectile in _active_pool:
		projectile.pre_pause_speed = projectile.speed
		_toggle_process_mode.call_deferred(projectile, false)

func _on_level_resumed() -> void:
	for projectile in _active_pool:
		projectile.speed = projectile.pre_pause_speed
		_toggle_process_mode.call_deferred(projectile, true)

#func _clear_pool() -> void:
	#for child in get_children():
		#queue_free()
