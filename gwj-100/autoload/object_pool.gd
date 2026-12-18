extends Node3D

const PLANET_PROJECTILE := preload("uid://blppkr4dyrdpo")

#@onready var planet_projectile_instance: InstancePlaceholder = %Projectile

#Currently hiding in the middle of the planet
var _pool_spawn_position := Vector3(0.0, 0.0, 0.0)

var _pool: Array[PlanetProjectile]

var _active_projectiles: Array[PlanetProjectile]

var _pool_size: int = 500

func _ready() -> void:
	_spawn_initial_pool(_pool_size)
	
	SignalBus.stagger_taken.connect(
		_on_signal_bus_stagger_taken
	)


func request_projectile_from_pool() -> PlanetProjectile:
	var projectile: PlanetProjectile
	#Check to see if pool is empty before popping back (fastest)
	if not _pool.is_empty():
		projectile = _pool.pop_back()
	#Code that executes when pool is empty, requires recycling the oldest
	#projectile in the active pool
	else:
		pass
	
	return projectile

func _spawn_initial_pool(pool_size: int) -> void:
	for i in range(pool_size):
		var planet_projectile := PLANET_PROJECTILE.instantiate() as PlanetProjectile
		add_child(planet_projectile)
		_reset_projectile(planet_projectile)
		_pool.append(planet_projectile)
	
	print(_pool)

func _on_projectile_timed_out_or_collided(projectile: PlanetProjectile) -> void:
	_return_projectile_to_pool(projectile)

func _enable_projectile(projectile: PlanetProjectile) -> void:
	projectile.collision_shape_3d

func _return_projectile_to_pool(projectile: PlanetProjectile) -> void:
	if _active_projectiles.has(projectile):
		_reset_projectile(projectile)
		_active_projectiles.erase(projectile)
		_pool.append(projectile)

func _return_all_projectiles_to_pool() -> void:
	for projectile in _active_projectiles:
		_return_projectile_to_pool(projectile)

#Resets back to base state without collision or visuals
func _reset_projectile(projectile: PlanetProjectile) -> void:
	#Hide Visuals
	projectile.visible = false
	#Turn off physics process
	projectile.process_mode = Node.PROCESS_MODE_DISABLED
	#Disable Collision
	projectile.collision_shape_3d.disabled = true
	#Reset Position
	projectile.global_position= _pool_spawn_position
	#Reset Timing
	projectile.elapsed_time = 0.0
	projectile.lifetime_seconds = 0.0
	#Resetting all the regular properties
	projectile.rotation_degrees = Vector3.ZERO
	projectile.global_position = Vector3.ZERO
	projectile.mesh_instance_3d.global_position = Vector3.ZERO
	projectile.mesh_instance_3d.rotation_degrees = Vector3.ZERO

func _on_signal_bus_stagger_taken() -> void:
	_return_all_projectiles_to_pool()
