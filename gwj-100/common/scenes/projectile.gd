## Projectile class that defines a projectile
class_name Projectile extends Node3D

## Variables for velocity, damage amount, lifetime timer, and mesh
<<<<<<< HEAD
@export var damage: int
@export var speed: float

var velocity: Vector3

@onready var timer: Timer = $Timer
=======
@export var velocity: Vector3
@export var damage: float
@onready var lifetime: Timer = $Timer
>>>>>>> cda46ebddf518fbcf7d0f36f5b08febd58f79126
@onready var mesh_instance_3d: MeshInstance3D = %MeshInstance3D

## Projectile movement
func _physics_process(_delta: float) -> void:
	position += velocity

## Lifetime timer timeout
func _on_timer_timeout() -> void:
	queue_free()

## Damage collision and calculation
##Used as override for virtual method by inherited classes
func _on_area_3d_area_entered(area: Area3D) -> void:
	pass
