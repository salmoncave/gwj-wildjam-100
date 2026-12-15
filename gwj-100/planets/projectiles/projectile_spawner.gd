class_name ProjectileSpawner extends Node3D

var x_pattern = preload("res://planets/projectiles/projectile_patterns/x_pattern.tscn")


enum PATTERN {Straight, Spin, CurvePattern, X}


@export var player_pivot: PlayerPivot
@export var curve: Curve
@export var set_pattern: PATTERN

@export_range(0.0, 2*PI)var projectile_dir_change: float = 0.0
@export	var projectile_count: int = 30
@export_range(0.0, 2*PI)var projectile_dir_change_step: float = 0.0
@export var projectile_pivot_meters: float

@onready var timer: Timer = $Timer
@onready var projectile_marker: Marker3D = $ProjectileMarker
@onready var pivot_pattern_template: PivotPatternTemplate = $PatternMarker/PivotPatternTemplate
@onready var projectile_pivot_point: InstancePlaceholder = %ProjectilePivotPoint

var pattern_spawned = false
var theta: float = wrap(0.0, -2*PI, 2*PI)

func _ready() -> void:
	pass

func _physics_process(delta: float) -> void:
		spawn_pattern()

func spawn_pattern() -> void:
	if pattern_spawned == false:
		pattern_spawned = true
		timer.start(10)
		if set_pattern == PATTERN.CurvePattern:
			pivot_pattern_template._ready()
				
				
		
		if set_pattern == PATTERN.X:
			var new_pattern = x_pattern.instantiate()
			$Marker3D.add_child(new_pattern)
			new_pattern.curve = curve
			new_pattern.speed = 60 
		
		if set_pattern == PATTERN.Spin:
			
			## Current angle of Marker, we need to incremantally change the angle, we need to spawn a bullet and send it in the direction of the marker angle
			spawn_projectile(theta)
			
			
			
			#var rotation_cap = 360.0
			#var projectile_count = 12
			#var offset_degrees = rotation_cap/projectile_count
			#for i in range(projectile_count):
				#var current_offset_degrees = offset_degrees * i
				#var normailized_dir: Vector2 = Vector2(sin(current_offset_degrees), cos(current_offset_degrees))
				#var new_projectile := projectile.create_instance() as PlanetProjectile
				#new_projectile.velocity = Vector3(normailized_dir.x, normailized_dir.y , 0) 
				#new_projectile.position = Vector3(normailized_dir.x, normailized_dir.y, 0)
				#new_projectile.mesh_instance_3d.position.x = projectile_pivot_meters
				#
				
				

func spawn_projectile(angle) -> void:
	
	theta = angle + projectile_dir_change
	for i in range(projectile_count):
		
		var active_projectile := projectile_pivot_point.create_instance() as ProjectilePivotPoint
		active_projectile.position = Vector3(0,0,0)
		var normilized_dir = Vector2(sin(angle + (projectile_dir_change_step*i)), cos(angle + (projectile_dir_change_step*i)))
		if normilized_dir.x < 0:
			active_projectile.speed = active_projectile.speed * -1
		active_projectile.rotation.y = normilized_dir.x
		#active_projectile.position.y = normilized_dir.y
		#active_projectile.projectile.mesh_instance_3d.position.y = active_projectile.rotation.y
		#active_projectile.projectile..x = projectile_pivot_meters
		
		

func _pattern_on_timer_timeout() -> void:
	pattern_spawned = false
