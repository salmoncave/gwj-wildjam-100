## Pivot Pattern Template is a parent class designed to create patterns of projectiles based on a Curve resource

class_name PatternTemplateSpawner extends Spawner

#Speed and Liftime of the pattern/projectiles
@export var speed: float
@export var projectile_lifetime_seconds: float
@export var pattern_curve: Curve
@export var interval_seconds: float = 1.0

@onready var spawn_timer: Timer = $Timer


var pattern_direction: int = 1

func _ready() -> void:
	super()
	enabled = false
	
	if speed > 0:
		pattern_direction = 1
	elif speed < 0:
		pattern_direction = -1
	

func start_spawning() -> void:
	if enabled:
		return
	spawn_timer.start(interval_seconds)

func stop_spawning() -> void:
	spawn_timer.stop()
	
func _set_enabled(set_enabled: bool) -> void:
	if set_enabled:
		spawn_timer.start(interval_seconds)
	else:
		stop_spawning()



func spawn_pattern(curve: Curve) -> void:
	if curve == null:
		pass
	
	#var player_pivot_dist := PlayerPivot.static_pivot_dist
	var projectile_pattern := _get_curve_point_array(curve)
	
	# For each point in the curve, spawns and sets a projectile to that point and moves the mesh to the player
	# plane on the orbit. Starts lifetime timer
	for point in projectile_pattern:
		var new_projectile := _spawn_projectile()
		var new_projectile_mesh = new_projectile.mesh_instance_3d
		
		new_projectile.rotation_degrees.y = (pattern_direction * point.x) + PlayerPivot.player_opposite_rotation_degrees_y
		new_projectile_mesh.position.y = point.y
		new_projectile_mesh.rotation_degrees.x = pattern_direction #Direction of the pattern (-1 or 1)
		#print(PlayerPivot.projectile_spawn_node_global_position)
		new_projectile_mesh.position.x = PlayerPivot.static_pivot_dist
		new_projectile.speed = speed * pattern_direction
		new_projectile.lifetime_seconds = projectile_lifetime_seconds
	

func _spawn_projectile() -> PlanetProjectile:
	var projectile := ObjectPool.request_projectile_from_pool(projectile_lifetime_seconds)
	return projectile

# Getter function that returns an array of points of our pattern curve
# @Param curve: the set pattern curve
# @Return an Array of each point on the curve as a Vector2
func _get_curve_point_array(curve: Curve) -> Array[Vector2]:
	var curve_array: Array[Vector2] = []
	
	for i in range(curve.point_count):
		curve_array.append(curve.get_point_position(i))
	
	return curve_array

func _pattern_on_timer_timeout() -> void:
	spawn_pattern(pattern_curve) 
