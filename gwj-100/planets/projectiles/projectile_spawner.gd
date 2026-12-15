class_name ProjectileSpawner extends Node3D

var x_pattern = preload("res://planets/projectiles/projectile_patterns/x_pattern.tscn")


enum PATTERN {Straight, Spin, CurvePattern, X}

@export var player_pivot: PlayerPivot
@export var curve: Curve
@export var set_pattern: PATTERN
@onready var timer: Timer = $Timer

@onready var projectile: InstancePlaceholder = %Projectile
@onready var projectile_marker: Marker3D = $ProjectileMarker
@onready var pivot_pattern_template: PivotPatternTemplate = $PatternMarker/PivotPatternTemplate

var pattern_spawned = false
var player_pivot_dist: float

func _ready() -> void:
	player_pivot_dist = player_pivot.pivot_dist_meters

func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("ui_select") && pattern_spawned == false:
		spawn_pattern(delta)
		timer.start()

func spawn_pattern(delta) -> void:
	pattern_spawned = true
	
	if set_pattern == PATTERN.CurvePattern:
		pivot_pattern_template._ready()
			
			
	
	if set_pattern == PATTERN.X:
		var new_pattern = x_pattern.instantiate()
		$Marker3D.add_child(new_pattern)
		new_pattern.curve = curve
		new_pattern.speed = 60 * delta
	
	if set_pattern == PATTERN.Spin:
		
		## Current angle of Marker, we need to incremantally change the angle, we need to spawn a bullet and send it in the direction of the marker angle
		var projectile_dir: float = 0.0
		var projectile_dir_change: float = wrapf(1.0, 0.0, 2*PI)
		var projectile_count: int = 10
		var projectile_dir_change_step: float = wrapf(1.0, 0.0, 2*PI)
		
		var aimed_angle = projectile_marker.rotation.z
		
		for i in range(projectile_count):
			var new_projectile := projectile.create_instance() as PlanetProjectile
			new_projectile.rotation = Vector3(sin(projectile_dir + (projectile_dir_change_step*i)), cos(projectile_dir + (projectile_dir_change_step*i)), 0)
			
			new_projectile.rotation.y = new_projectile.rotation.x * (10 * delta)
			new_projectile.position.y = new_projectile.rotation.y * (10 * delta)
			new_projectile.mesh_instance_3d.position.x = player_pivot_dist
			
			new_projectile.lifetime.start(3)
			
			
			projectile_dir = aimed_angle + projectile_dir_change
		
		
		#var rotation_cap = 360.0
		#var projectile_count = 12
		#var offset_degrees = rotation_cap/projectile_count
		#for i in range(projectile_count):
			#var current_offset_degrees = offset_degrees * i
			#var normailized_dir: Vector2 = Vector2(sin(current_offset_degrees), cos(current_offset_degrees))
			#var new_projectile := projectile.create_instance() as PlanetProjectile
			#new_projectile.velocity = Vector3(normailized_dir.x, normailized_dir.y , 0) * (10 * delta)
			#new_projectile.position = Vector3(normailized_dir.x, normailized_dir.y, 0)
			
			
			



func _pattern_on_timer_timeout() -> void:
	pattern_spawned = false
