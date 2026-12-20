class_name Saturn extends Planet


@onready var planet_static_ring: PlanetStaticRing = $PlanetStaticRing
@onready var planet_static_ring_2: PlanetStaticRing = $PlanetStaticRing2
#@onready var pringle_projectile_spawner: PringleProjectileSpawner = $CircleSpawner/PringleProjectileSpawner
@onready var pattern_template_spawner: PatternTemplateSpawner = $PatternTemplateSpawner
@onready var pattern_template_spawner_2: PatternTemplateSpawner = $PatternTemplateSpawner2

var pringle_spawner_array: Array[PringleProjectileSpawner] = []

func _on_signal_bus_level_started() -> void:
	planet_static_ring.enabled = true
	planet_static_ring_2.enabled = true
	attack_pattern_animation_player.play("saturn/ring_pos_rot")
	
	pattern_template_spawner.enabled = true
	pattern_template_spawner_2.enabled = true
func _on_circle_spawner_added_scene(scene: Node3D) -> void:
	pringle_spawner_array.append(scene)
	
func start_pringle_spawners() -> void:
	for spawner in pringle_spawner_array:
		spawner.enabled = true
