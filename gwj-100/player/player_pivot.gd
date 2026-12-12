@tool
class_name PlayerPivot extends Marker3D

@export var pivot_dist_meters: float = 0.0:
	set(value):
		pivot_dist_meters = value
		
		if _in_editor:
			if is_node_ready():
				_adjust_player_distance(pivot_dist_meters)

@export var _speed_rotation_degrees: float = 5.0

@onready var player: Player = %Player

var _in_editor = Engine.is_editor_hint()

func _ready() -> void:
	#if not Engine.is_editor_hint():
		#_adjust_player_distance(pivot_dist_meters)
	pass

func _physics_process(delta: float) -> void:
	if _in_editor:
		return
	
	var input_rot_y := Input.get_axis("left", "right")
	var input_rot_z := Input.get_axis("down", "up")
	
	rotation_degrees.y += _speed_rotation_degrees * input_rot_y * delta
	rotation_degrees.z += _speed_rotation_degrees * input_rot_z * delta

func _adjust_player_distance(new_dist_meters) -> void:
	player.position.x = new_dist_meters
