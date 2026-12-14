## Projectile class that defines a projectile

class_name Projectile extends Node3D

# Variables for velocity, damage amount, lifetime timer, and mesh
@export var velocity: Vector3
@export var damage: float
@onready var timer: Timer = $Timer
@onready var mesh_instance_3d: MeshInstance3D = %MeshInstance3D

# Projectile movement
func _physics_process(delta: float) -> void:
	position += velocity

# Lifetime timer timeout
func _on_timer_timeout() -> void:
	queue_free()

# Damage collision and calculation
func _on_area_3d_area_entered(area: Area3D) -> void:
	if area.owner is Player:
		var player := area.owner as Player
		player.take_damage(damage)
		queue_free()
	
