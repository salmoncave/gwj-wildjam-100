class_name ProjectileSpawner2 extends Node3D

@export_range(0.0, 2*PI)var projectile_dir_change: float = 0.0
@export	var projectile_count: int = 30
@export_range(0.0, 2*PI)var projectile_dir_change_step: float = 0.0
@export var projectile_dist_meters: float

@onready var projectile_pivot: InstancePlaceholder = %Projectile
@onready var spawn_timer: Timer = $Timer

var theta: float = 0.0
var spawned_projectiles = false

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
	if Input.is_action_just_released("ui_select"):
		spawn_projectile(theta)

func spawn_projectile(angle) -> Projectile:
	var active_projectile_pivot : Projectile
	
	if spawned_projectiles == false:
		spawned_projectiles = true
		spawn_timer.start(6)
		
		theta = angle + projectile_dir_change
		for i in range(projectile_count):
			active_projectile_pivot = projectile_pivot.create_instance() as Projectile
			var active_projectile = active_projectile_pivot.mesh_instance_3d
			active_projectile.rotation = Vector3(sin(angle + (projectile_dir_change_step * i)), cos(angle + (projectile_dir_change_step * i)), 0)
			active_projectile.position.x = projectile_dist_meters
			#active_projectile.position.y = active_projectile.position.y + active_projectile.rotation.y 
			
	
	
	return active_projectile_pivot


func _spawn_timer_timeout() -> void:
	spawned_projectiles = false
