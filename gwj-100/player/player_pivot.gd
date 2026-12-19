@tool
class_name PlayerPivot extends Marker3D

@export var pivot_dist_meters: float = 0.0:
	set(value):
		pivot_dist_meters = value
		
		#if _in_editor:
		if is_node_ready():
			_adjust_player_distance(pivot_dist_meters)
			static_pivot_dist = pivot_dist_meters

@onready var player: Player = %Player
@onready var projectile_spawn_node_3d: Node3D = %ProjectileSpawnNode3D

static var static_pivot_dist: float = 0.0
static var projectile_spawn_node_global_position: Vector3
static var player_opposite_rotation_degrees_y: float

var _player_in_move_area: bool = false

func _ready() -> void:
	#if not Engine.is_editor_hint():
		#_adjust_player_distance(pivot_dist_meters)
	pass

func _physics_process(_delta: float) -> void:
	if not Engine.is_editor_hint():
		projectile_spawn_node_global_position = projectile_spawn_node_3d.global_position
		player_opposite_rotation_degrees_y = wrapf(self.rotation_degrees.y - 180, 0.0, 360.0)

func _adjust_player_distance(new_dist_meters) -> void:
	player.position.x = new_dist_meters
	projectile_spawn_node_3d.position.x = -player.position.x

func _on_player_move_area_3d_area_entered(area: Area3D) -> void:
	if area.owner is Player:
		_player_in_move_area = true

func _on_player_move_area_3d_area_exited(area: Area3D) -> void:
	if area.owner is Player:
		_player_in_move_area = false
