class_name PlanetNeptune extends Planet

var _vert_spawners: Array[ProjectileVertSpawner]

@onready var circle_spawner: CircleSpawner = %CircleSpawner
@onready var circle_spawner_2: CircleSpawner = %CircleSpawner2

@onready var projectile_vert_spawner: ProjectileVertSpawner = %ProjectileVertSpawner
@onready var projectile_vert_spawner_2: ProjectileVertSpawner = %ProjectileVertSpawner2
@onready var anim_player_2: AnimationPlayer = %AnimPlayer2

func _on_signal_bus_level_started() -> void:
	projectile_vert_spawner.enabled = true
	projectile_vert_spawner_2.enabled = true
	anim_player_2.play("AnimPlayer2")
	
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
