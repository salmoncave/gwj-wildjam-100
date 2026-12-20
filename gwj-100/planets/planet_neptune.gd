class_name PlanetNeptune extends Planet

var _vert_spawners: Array[ProjectileVertSpawner]

@onready var circle_spawner: CircleSpawner = %CircleSpawner
@onready var circle_spawner_2: CircleSpawner = %CircleSpawner2

func _on_signal_bus_level_started() -> void:
	start_vert_spawners()
	circle_spawner.rotation_degrees.y -= 30.0
	circle_spawner_2.rotation_degrees.y -= 33.0
	attack_pattern_animation_player.play("neptune_pattern/neptune_pattern")

func start_vert_spawners() -> void:
	for spawner in _vert_spawners:
		spawner.enabled = true

func stop_vert_spawners() -> void:
	for spawner in _vert_spawners:
		spawner.enabled = false

func _on_circle_spawner_added_scene(scene: Node3D) -> void:
	_vert_spawners.append(scene)
