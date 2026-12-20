class_name PlanetNeptune extends Planet

var _vert_spawners: Array[ProjectileVertSpawner]

func _on_signal_bus_level_started() -> void:
	start_vert_spawners()

func start_vert_spawners() -> void:
	for spawner in _vert_spawners:
		spawner.enabled = true

func stop_vert_spawners() -> void:
	for spawner in _vert_spawners:
		spawner.enabled = false

func _on_circle_spawner_added_scene(scene: Node3D) -> void:
	_vert_spawners.append(scene)
