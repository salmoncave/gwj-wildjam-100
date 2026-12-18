## Pivot Pattern Template is a parent class designed to create patterns of projectiles based on a Curve resource

class_name PivotPatternTemplate extends Node3D

#Speed and Liftime of the pattern/projectiles
@export var speed: float
@export var projectile_lifetime_seconds: float


# Place holder for instantiating a projectile
@onready var projectile_instance_placeholder: InstancePlaceholder = %PlanetProjectile



func _ready() -> void:
	pass

#Sets the the projectile speed of the rotation around the planet
func _physics_process(delta: float) -> void:
	rotation_degrees.y += speed * delta

func set_projectile_curve(curve: Curve) -> void:
	var player_pivot_dist := PlayerPivot.static_pivot_dist
	
	var projectile_pattern := _get_curve_point_array(curve)
	
	# For each point in the curve, spawns and sets a projectile to that point and moves the mesh to the player
	# plane on the orbit. Starts lifetime timer
	for point in projectile_pattern:
		var new_projectile := _spawn_projectile()
		new_projectile.rotation.y = point.x
		new_projectile.position.y = point.y
		new_projectile.mesh_instance_3d.position.x = player_pivot_dist

func _spawn_projectile() -> PlanetProjectile:
	projectile_instance_placeholder.lifetime_seconds = projectile_lifetime_seconds
	var projectile := projectile_instance_placeholder.create_instance() as PlanetProjectile
	#projectile.lifetime_seconds = projectile_lifetime_seconds
	return projectile

# Getter function that returns an array of points of our pattern curve
# @Param curve: the set pattern curve
# @Return an Array of each point on the curve as a Vector2
func _get_curve_point_array(curve: Curve) -> Array[Vector2]:
	var curve_array: Array[Vector2] = []
	
	for i in range(curve.point_count):
		curve_array.append(curve.get_point_position(i))
	
	return curve_array
