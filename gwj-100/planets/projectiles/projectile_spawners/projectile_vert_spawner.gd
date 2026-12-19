class_name ProjectileVertSpawner extends Spawner

enum SpawnType {
	UP,
	DOWN,
}

@export var spawn_type := SpawnType.UP
@export var speed_meters: float = 10.0
@export var interval_seconds: float = 2.0
@export var projectile_lifetime: float = 2.0

@onready var spawn_timer: Timer = %SpawnTimer 

var projectiles: Array[PlanetProjectile]
var projectile_velocity: Vector3

var is_paused: bool = false

func _ready() -> void:
	super()
	enabled = false
	
	var dir: Vector3
	match spawn_type:
		SpawnType.UP:
			dir = Vector3.UP
		SpawnType.DOWN:
			dir = Vector3.DOWN
	
	projectile_velocity = dir * speed_meters

func _spawn_projectiles() -> void:
	var new_projectile := ObjectPool.request_projectile_from_pool(projectile_lifetime)
	
	new_projectile.projectile_timed_out_or_collided.connect(
		_on_projectile_timed_out_or_collided
	)
	
	new_projectile.global_position = self.global_position
	
	projectiles.append(new_projectile)

func _on_projectile_timed_out_or_collided(projectile: PlanetProjectile):
	if projectile.projectile_timed_out_or_collided.is_connected(
		_on_projectile_timed_out_or_collided):
			projectile.projectile_timed_out_or_collided.disconnect(
				_on_projectile_timed_out_or_collided)
	
	if projectiles.has(projectile):
		projectiles.erase(projectile)

func _physics_process(delta: float) -> void:
	if projectiles.is_empty():
		return
	for projectile in projectiles:
		if not is_paused:
			projectile.position += projectile_velocity * delta

func pause_spawning() -> void:
	super()
	is_paused = true

func resume_spawning() -> void:
	super()
	is_paused = false

func start_spawning() -> void:
	if enabled:
		return
	spawn_timer.start(interval_seconds)

func stop_spawning() -> void:
	spawn_timer.stop()

func _set_enabled(set_enabled: bool) -> void:
	if set_enabled:
		spawn_timer.start(interval_seconds)
	else:
		stop_spawning()

func _on_spawn_timer_timeout() -> void:
	_spawn_projectiles()
