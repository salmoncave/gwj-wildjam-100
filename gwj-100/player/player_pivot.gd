@tool
class_name PlayerPivot extends Marker3D

@export var pivot_dist_meters: float = 0.0:
	set(value):
		pivot_dist_meters = value
		
		#if _in_editor:
		if is_node_ready():
			_adjust_player_distance(pivot_dist_meters)
			static_pivot_dist = pivot_dist_meters

@export var _speed_rotation_degrees: float = 5.0

@export var z_clamp_degrees_movement := 90.0 

@export_range(0.0, 90.0, 1.0) var z_clamp_degrees_up := 45.0
@export_range(-90.0, 0.0, 1.0) var z_clamp_degrees_down := -45.0

@onready var player: Player = %Player
@onready var projectile_spawn_node_3d: Node3D = %ProjectileSpawnNode3D

static var static_pivot_dist: float = 0.0

var _in_editor = Engine.is_editor_hint()
var _player_in_move_area: bool = false

func _ready() -> void:
	#if not Engine.is_editor_hint():
		#_adjust_player_distance(pivot_dist_meters)
	pass

func _physics_process(delta: float) -> void:
	if _in_editor:
		return
	
	var input_rot_y := Input.get_axis("left", "right")
	#var input_rot_z := Input.get_axis("down", "up")

	rotation_degrees.y = wrapf(
		rotation_degrees.y + _speed_rotation_degrees * input_rot_y * delta, 0.0, 360.0
		)
	
	#rotation_degrees.z = clampf(
		#rotation_degrees.z + _speed_rotation_degrees * input_rot_z * delta,
		#z_clamp_degrees_down, z_clamp_degrees_up
		#)
	#

func _adjust_player_distance(new_dist_meters) -> void:
	player.position.x = new_dist_meters
	projectile_spawn_node_3d.position.x = -player.position.x

func _on_player_move_area_3d_area_entered(area: Area3D) -> void:
	if area.owner is Player:
		_player_in_move_area = true

func _on_player_move_area_3d_area_exited(area: Area3D) -> void:
	if area.owner is Player:
		_player_in_move_area = false
