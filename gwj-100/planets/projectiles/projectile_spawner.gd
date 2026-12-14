class_name ProjectileSpawner extends Node3D

var x_pattern = preload("res://planets/projectiles/projectile_patterns/x_pattern.tscn")
var PROJECTILE = preload("uid://c74up3tr88dbe")

enum PATTERN {Straight, Spin, Wave, X}

@export var curve: Curve
@export var set_pattern: PATTERN
@onready var timer: Timer = $Timer

var pattern_spawned = false


func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("ui_select") && pattern_spawned == false:
		spawn_pattern(delta)
		timer.start()

func spawn_pattern(delta) -> void:
	pattern_spawned = true
	
	if set_pattern == PATTERN.Wave:
		for point in range(curve.point_count):
			var new_wave = PROJECTILE.instantiate()
			$Marker3D.add_child(new_wave)
			var wave_point = $Marker3D.get_child(point)
			wave_point.speed = 60 * delta
			wave_point.position.x = curve.get_point_position(point).x
			wave_point.position.y = curve.get_point_position(point).y
			
			
	
	if set_pattern == PATTERN.X:
		var new_pattern = x_pattern.instantiate()
		$Marker3D.add_child(new_pattern)
		new_pattern.curve = curve
		new_pattern.speed = 60 * delta


func _on_timer_timeout() -> void:
	pattern_spawned = false
