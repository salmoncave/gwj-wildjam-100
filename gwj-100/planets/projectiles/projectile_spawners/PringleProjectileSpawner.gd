class_name PringleProjectileSpawner extends Spawner


@export_range(0.0, TAU) var theta: float = 0.0
@export_range(0.0, TAU) var projectile_dir_change: float = 0.0
@export_range(0.0, TAU) var projectile_dir_change_step: float = 0.0
@export	var projectile_count: int = 30
@export var speed: float
@export var projectile_lifetime: float = 10.0
@export var interval_seconds: float = 1.0

@onready var spawn_timer: Timer = $Timer

var offset: float = 0.0



func _ready() -> void:
	super()
	enabled = false

func start_spawning() -> void:
	if enabled:
		return
	#print("a")
	spawn_timer.start(interval_seconds)

func stop_spawning() -> void:
	spawn_timer.stop()
	
func _set_enabled(set_enabled: bool) -> void:
	if set_enabled:
		spawn_timer.start(interval_seconds)
	else:
		stop_spawning()

func spawn_projectile(angle) -> void:
	
	theta = wrapf(angle + projectile_dir_change, 0.0, 360.0)
	for i in range(projectile_count):
		_setting_projectile(angle, i)

func _setting_projectile(angle: float, iterator: int) -> void:
	var active_projectile_pivot := ObjectPool.request_projectile_from_pool(projectile_lifetime)
	var active_projectile = active_projectile_pivot.mesh_instance_3d
	active_projectile.rotation_degrees = Vector3(cos(angle + (projectile_dir_change_step * iterator)), sin(angle + (projectile_dir_change_step * iterator)), 0).normalized()
	active_projectile.position = self.global_position
	active_projectile_pivot.speed = speed

func _spawn_timer_timeout() -> void:
	spawn_projectile(theta)
