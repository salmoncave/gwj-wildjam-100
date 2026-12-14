class_name PivotPatternTemplate extends Node3D

@export var speed: float
@export var lifetime: float

@export var player_pivot: PlayerPivot
@export var pattern_curve : Curve

@onready var projectile_instance_placeholder: InstancePlaceholder = %Projectile


func _ready() -> void:
	var player_pivot_dist := player_pivot.pivot_dist_meters
	
	var projectile_pattern := _get_curve_point_array(pattern_curve)
	
	for point in projectile_pattern:
		var new_projectile := _spawn_projectile()
		new_projectile.rotation.y = point.x
		new_projectile.position.y = point.y
		new_projectile.mesh_instance_3d.x = player_pivot_dist
		new_projectile.timer.start(lifetime)


func _physics_process(delta: float) -> void:
	rotation_degrees.y += speed * delta
	
	
func _spawn_projectile() -> Projectile:
	var projectile := projectile_instance_placeholder.create_instance() as Projectile
	return projectile

func _get_curve_point_array(curve: Curve) -> Array[Vector2]:
	var curve_array: Array[Vector2] = []
	
	for i in range(curve.point_count):
		curve_array.append(curve.get_point_position(i))
	
	return curve_array
