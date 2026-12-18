class_name PlanetStaticRing extends Node3D

@onready var projectile: InstancePlaceholder = %Projectile

@export var num_projectiles := 10
@export var ring_radius := 10.0

func _ready() -> void:
	
	var positions := _arrange_in_circle(num_projectiles, ring_radius)
	for pos in positions:
		var instance := projectile.create_instance() as Node3D
		instance.global_position = pos

func _arrange_in_circle(num_elements: int, radius: float, _center = Vector3.ZERO) -> Array[Vector3]:
	var output: Array[Vector3] = []
	var offset: float = 2.0 * PI / abs(num_elements) # could verify that n is non-zero and
	for i in range(num_elements):
		var pos = Vector2(
			radius * cos(i * offset), 
			radius * sin(i * offset)
			)
		output.append(Vector3(pos.x, 0.0, pos.y) + _center)

	return output 
