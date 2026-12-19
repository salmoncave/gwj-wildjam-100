class_name Saturn extends Planet


@onready var planet_static_ring: PlanetStaticRing = $PlanetStaticRing
@onready var planet_static_ring_2: PlanetStaticRing = $PlanetStaticRing2
#@onready var pringle_projectile_spawner: PringleProjectileSpawner = $CircleSpawner/PringleProjectileSpawner

var pringle_spawner_array: Array[PringleProjectileSpawner] = []

func _on_signal_bus_level_started() -> void:
	planet_static_ring.enabled = true
	planet_static_ring_2.enabled = true
	#attack_pattern_animation_player.play("saturn/ring_pos_rot")
	
	for spawner in pringle_spawner_array:
		print(spawner.global_position)
		spawner.enabled = true
		print(spawner.enabled)
	


func _on_circle_spawner_added_scene(scene: Node3D) -> void:
	pringle_spawner_array.append(scene)
