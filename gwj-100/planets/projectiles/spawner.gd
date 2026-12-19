class_name Spawner extends Node3D

func _ready() -> void:
	SignalBus.stagger_complete.connect(start_spawning)
	SignalBus.stagger_taken.connect(stop_spawning)

func start_spawning() -> void:
	pass

func stop_spawning() -> void:
	pass
