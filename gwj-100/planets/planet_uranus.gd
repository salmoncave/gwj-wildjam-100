class_name Uranus extends Planet

@onready var circle_spawner: CircleSpawner = %CircleSpawner

@onready var planet_static_ring: PlanetStaticRing = %PlanetStaticRing
@onready var pringle_projectile_spawner: PringleProjectileSpawner = %PringleProjectileSpawner

var _vert_spawners: Array[ProjectileVertSpawner]
var _pringle_spawners: Array[PringleProjectileSpawner]

func _ready() -> void:
	super()

func _on_signal_bus_level_started() -> void:
	attack_pattern_animation_player.play("uranus_attacks/attack_pattern_00")

func toggle_pringle_spawner(toggle: bool) -> void:
	for spawner in _pringle_spawners:
		spawner.enabled = toggle

func start_vert_spawners() -> void:
	for spawner in _vert_spawners:
		spawner.enabled = true

func stop_vert_spawners() -> void:
	for spawner in _vert_spawners:
		spawner.enabled = false

func enable_ring() -> void:
	planet_static_ring.enabled = true

func disable_ring() -> void:
	planet_static_ring.enabled = false

func _on_circle_spawner_added_scene(scene: Node3D) -> void:
	_vert_spawners.append(scene)


func _on_circle_spawner_2_added_scene(scene: Node3D) -> void:
	_pringle_spawners.append(scene)
