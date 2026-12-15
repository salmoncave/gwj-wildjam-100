class_name ProjectileSpawner2 extends Node3D

@export_range(0.0, 2*PI)var projectile_dir_change: float = 0.0
@export	var projectile_count: int = 30
@export_range(0.0, 2*PI)var projectile_dir_change_step: float = 0.0

@onready var projectile_pivot_point: InstancePlaceholder = %ProjectilePivotPoint
@onready var spawn_timer: Timer = $Timer

var theta: float = 0.0
var spawned_projectiles = false

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	spawn_projectile(theta)

func spawn_projectile(angle) -> ProjectilePivotPoint:
	var active_projectile : ProjectilePivotPoint
	
	if spawned_projectiles == false:
		spawned_projectiles = true
		spawn_timer.start(5)
		
		theta = angle + projectile_dir_change
		for i in range(projectile_count):
			active_projectile = projectile_pivot_point.create_instance() as ProjectilePivotPoint
			active_projectile.projectile.rotation = Vector3(sin(angle + (projectile_dir_change_step*i)), cos(angle + (projectile_dir_change_step*i)), 0)
			active_projectile.projectile.position.x = self.position.x
	
	
	return active_projectile


func _spawn_timer_timeout() -> void:
	spawned_projectiles = false
