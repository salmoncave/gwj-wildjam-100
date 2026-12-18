class_name Uranus extends Planet

#@onready var ring_projectile_spawner: ProjectileSpawner = $RingProjectileSpawner

var _vert_spawners: Array[ProjectileVertSpawner]

func _ready() -> void:
	super()

func start_vert_spawners() -> void:
	pass

func stop_vert_spawners() -> void:
	pass

func _on_circle_spawner_added_scene(scene: Node3D) -> void:
	_vert_spawners.append(scene)
