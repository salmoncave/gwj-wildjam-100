## Projectile class that defines a projectile
class_name Projectile extends Node3D

## Variables for velocity, damage amount, lifetime timer, and mesh
@export var damage: int
@export var speed: float

var velocity: Vector3
var rotation_direction: float


@onready var timer: Timer = $Timer
@onready var mesh_instance_3d: MeshInstance3D = %MeshInstance3D	

## Projectile movement
func _physics_process(delta: float) -> void:
	#rotation_degrees.y += speed * delta
	#position.y += velocity.y 
	pass

## Lifetime timer timeout
func _on_timer_timeout() -> void:
	queue_free()

## Damage collision and calculation
##Used as override for virtual method by inherited classes
func _on_area_3d_area_entered(area: Area3D) -> void:
	pass
