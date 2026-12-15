extends Node3D


@onready var projectile_spawner: ProjectileSpawner = $ProjectileSpawner
@onready var camera_3d: Camera3D = $Camera3D
@onready var camera_3d_2: Camera3D = $Camera3D2
@onready var camera_3d_3: Camera3D = $Camera3D3

var current_camera: Camera3D
var current_camera_id: int = 0
var camera_list: Array[Camera3D] = []


func _ready() -> void:
	var camera_index = 0
	
	for child in get_children():
		if child is Camera3D:
			camera_list.append(child)
			camera_index += 1
			if child.current == true:
				current_camera = child
				current_camera_id = camera_index - 1
	
	#print(current_camera)
	#print(camera_list)
	

func _physics_process(delta: float) -> void:
	projectile_spawner._physics_process(delta)
	swap_camera()

func swap_camera() -> void:	
	if Input.is_action_just_released("ui_focus_next"):
		#print(current_camera_id)
		#print(current_camera)
		current_camera = camera_list[wrapf(current_camera_id + 1, 0, camera_list.size())]
		current_camera_id = wrapf(current_camera_id + 1, 0, camera_list.size())
		current_camera.current = true
		#print(current_camera)
		#print(current_camera.current)
