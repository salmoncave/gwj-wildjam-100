class_name Player extends Node3D

#Should move around like you are actually revolving around the planet you are fighting
#
#Camera should stay fixed, focused on the planet at all times. Either first or third person.
@onready var player_mesh: MeshInstance3D = %PlayerMesh

@export var look_at_target: Node3D
@export var move_speed: float = 10.0

@export var z_clamp_lr_meters: float = 10.0
@export var y_clamp_ud_meters: float = 10.0

@export var error_margin: float = 1.0

func _physics_process(delta: float) -> void:
	if look_at_target:
		player_mesh.look_at(look_at_target.global_position, Vector3.UP, true)
	
	var input_lr := Input.get_axis("right", "left")
	var input_ud := Input.get_axis("down", "up")
	
	position.z = clampf(position.z + (input_lr * move_speed * delta), -z_clamp_lr_meters, z_clamp_lr_meters)
	position.y = clampf(position.y + (input_ud * move_speed * delta), -y_clamp_ud_meters, y_clamp_ud_meters)
	
	
