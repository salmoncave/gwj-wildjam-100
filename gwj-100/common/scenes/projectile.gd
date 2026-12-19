## Projectile class that defines a projectile
class_name Projectile extends Node3D

## Variables for velocity, damage amount, lifetime timer, and mesh
@export var damage: int
@export var speed: float

var pre_pause_speed: float = 0.0
var velocity: Vector3
var rotation_direction: Vector3

@onready var mesh_instance_3d: MeshInstance3D = %MeshInstance3D	
@onready var area_3d: Area3D = %Area3D
@onready var collision_shape_3d: CollisionShape3D = %CollisionShape3D

## Damage collision and calculation
##Used as override for virtual method by inherited classes
func _on_area_3d_area_entered(_area: Area3D) -> void:
	pass
