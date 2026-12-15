class_name WeakspotArea extends Area3D

const ALBEDO_MAX_HP := Color(1.0, 0.0, 0.0, 0.294)
const ALBEDO_MED_HP := Color(1.0, 0.0, 0.0, 0.588)
const ALBEDO_LOW_HP := Color(1.0, 0.0, 0.0, 1.0)

signal weakpoint_broken

var weakpoint_health: int = 3

@onready var mesh_instance_3d: MeshInstance3D = %MeshInstance3D
@onready var collision_shape_3d: CollisionShape3D = %CollisionShape3D

func _ready() -> void:
	_set_texture_albedo(ALBEDO_MAX_HP)

func hit() -> void:
	weakpoint_health -= 1
	
	if weakpoint_health == 1:
		_set_texture_albedo(ALBEDO_LOW_HP)
	else:
		_set_texture_albedo(ALBEDO_MED_HP)
	
	if weakpoint_health <= 0:
		weakpoint_broken.emit()
		queue_free()

func _set_texture_albedo(color: Color) -> void:
	mesh_instance_3d.mesh.material.albedo_color = color
