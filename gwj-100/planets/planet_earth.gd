class_name Earth extends Planet

@onready var projectile_spawner: PatternTemplateSpawner = $PatternTemplateSpawner
@onready var planet_static_ring: PlanetStaticRing = $PlanetStaticRing

var pringle_spawner_array: Array[PringleProjectileSpawner] = []
var pringle_header_array: Array[PringleProjectileSpawner] = []

func _ready() -> void:
	super()


func _on_signal_bus_level_started() -> void:
	
	planet_static_ring.enabled = true
	attack_pattern_animation_player.play("earth/ring_movement")
	start_pringle_spawners()
	start_pringle_header_spawners()
	
	


func start_pringle_spawners() -> void:
	for spawner in pringle_spawner_array:
		spawner.enabled = true

func start_pringle_header_spawners() -> void:
	for spawner in pringle_header_array:
		spawner.enabled = true

func stop_pring_spawners() -> void:
	for spawner in pringle_spawner_array:
		spawner.enabled = false
	
func stop_pringle_header_spawners() -> void:
	for spawner in pringle_header_array:
		spawner.enabled = false

func _on_circle_spawner_added_scene(scene: Node3D) -> void:
	pringle_spawner_array.append(scene)


func _on_circle_spawner_high_added_scene(scene: Node3D) -> void:
	pringle_header_array.append(scene)


func _on_circle_spawner_low_added_scene(scene: Node3D) -> void:
	pringle_header_array.append(scene)
