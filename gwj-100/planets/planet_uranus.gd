class_name Uranus extends Planet

@onready var circle_spawner: CircleSpawner = %CircleSpawner

var _vert_spawners: Array[ProjectileVertSpawner]

func _ready() -> void:
	super()

func _on_signal_bus_level_started() -> void:
	pass

func start_vert_spawners() -> void:
	for spawner in _vert_spawners:
		spawner.enabled = true

func stop_vert_spawners() -> void:
	for spawner in _vert_spawners:
		spawner.enabled = false

func enable_ring() -> void:
	circle_spawner.enabled = true

func disable_ring() -> void:
	circle_spawner.enabled = false

func _on_circle_spawner_added_scene(scene: Node3D) -> void:
	_vert_spawners.append(scene)
