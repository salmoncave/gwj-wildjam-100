class_name ProjectileSpawner extends Node3D

enum PATTERN {Straight, Spin, CurvePattern, X}

@export var pattern_curve: Curve
@export var set_pattern: PATTERN
@export var pattern_rotation_speed_degrees: float
@export var projectile_lifetime_seconds: float

@onready var spawn_timer: Timer = $Timer
@onready var pivot_pattern_template: PivotPatternTemplate = $PivotPatternTemplate

var pattern_spawned = false
var spawn_timer_seconds: float


func spawn_pattern() -> void:
	pivot_pattern_template.set_projectile_curve(pattern_curve)
	pivot_pattern_template.speed = pattern_rotation_speed_degrees
	pivot_pattern_template.projectile_lifetime_seconds = projectile_lifetime_seconds
	spawn_timer.start(spawn_timer_seconds)

func start_spawning(spawn_interval_secs: float) -> void:
	spawn_timer_seconds = spawn_interval_secs
	spawn_timer.start(spawn_timer_seconds)

func stop_spawning() -> void:
	spawn_timer.stop()

func _pattern_on_timer_timeout() -> void:
	spawn_pattern()
