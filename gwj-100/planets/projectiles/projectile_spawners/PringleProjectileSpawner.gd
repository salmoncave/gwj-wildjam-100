class_name PringleProjectileSpawner extends Node3D

@export_range(0.0, 360.0)var projectile_dir_change: float = 0.0
@export	var projectile_count: int = 30
@export_range(0.0, 360.0)var projectile_dir_change_step: float = 0.0
#@export var projectile_dist_meters: float
@export var speed: float

@onready var projectile_pivot: InstancePlaceholder = %Projectile
@onready var spawn_timer: Timer = $Timer

var theta: float = 0.0
var spawned_projectiles = false

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	spawn_projectile(theta)

func spawn_projectile(angle) -> void:
	var active_projectile_pivot : Projectile
	
	if spawned_projectiles == false:
		spawned_projectiles = true
		spawn_timer.start(.5)
		theta = wrapf(angle + projectile_dir_change, 0.0, 360.0)
		for i in range(projectile_count):
			_setting_projectile(angle, i)
			


func _setting_projectile(angle: float, iterator: int) -> void:
	var active_projectile_pivot : Projectile
	active_projectile_pivot = projectile_pivot.create_instance() as Projectile
	var active_projectile = active_projectile_pivot.mesh_instance_3d
	active_projectile.rotation_degrees = Vector3(sin(angle + (projectile_dir_change_step * iterator)), cos(angle + (projectile_dir_change_step * iterator)), 0).normalized()
	active_projectile.position.x = PlayerPivot.static_pivot_dist
	active_projectile_pivot.speed = speed

func _spawn_timer_timeout() -> void:
	spawned_projectiles = false
