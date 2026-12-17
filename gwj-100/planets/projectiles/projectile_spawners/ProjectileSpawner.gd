class_name ProjectileSpawner extends Node3D

enum PATTERN {Straight, Spin, CurvePattern, X}


@export var player_pivot: PlayerPivot
@export var curve: Curve
@export var set_pattern: PATTERN

@export_range(0.0, 2*PI)var projectile_dir_change: float = 0.0
@export	var projectile_count: int = 30
@export_range(0.0, 2*PI)var projectile_dir_change_step: float = 0.0
@export var projectile_pivot_meters: float

@onready var timer: Timer = $Timer
@onready var pivot_pattern_template: PivotPatternTemplate = $PatternMarker/PivotPatternTemplate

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
			pass
			#var new_pattern = x_pattern.instantiate()
			#$Marker3D.add_child(new_pattern)
			#new_pattern.curve = curve
			#new_pattern.speed = 60 
	
		
		

func _pattern_on_timer_timeout() -> void:
	pattern_spawned = false
