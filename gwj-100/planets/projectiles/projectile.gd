class_name Projectile extends Node3D

@onready var timer: Timer = $Timer
@onready var mesh_instance_3d: MeshInstance3D = %MeshInstance3D

func _on_timer_timeout() -> void:
	queue_free()
