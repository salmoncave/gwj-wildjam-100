class_name PringleProjectileSpawner extends Node3D

@export_range(0.0, 360.0)var projectile_dir_change: float = 0.0
@export	var projectile_count: int = 30
@export_range(0.0, 360.0)var projectile_dir_change_step: float = 0.0
@export var speed: float

@onready var projectile: InstancePlaceholder = %Projectile
@onready var spawn_timer: Timer = $Timer

var theta: float = 0.0

func _ready() -> void:
	pass


func spawn_projectile(angle) -> void:
	
	theta = wrapf(angle + projectile_dir_change, 0.0, 360.0)
	for i in range(projectile_count):
		_setting_projectile(angle, i)
	
	#spawn_timer.start(.5)


func _setting_projectile(angle: float, iterator: int) -> void:
	var active_projectile_pivot := projectile.create_instance() as PlanetProjectile
	active_projectile_pivot.process_mode = Node.PROCESS_MODE_INHERIT
	var active_projectile = active_projectile_pivot.mesh_instance_3d
	active_projectile.rotation_degrees = Vector3(sin(angle + (projectile_dir_change_step * iterator)), cos(angle + (projectile_dir_change_step * iterator)), 0).normalized()
	active_projectile.position.x = PlayerPivot.static_pivot_dist
	active_projectile_pivot.speed = speed

func _spawn_timer_timeout() -> void:
	spawn_projectile(theta)
