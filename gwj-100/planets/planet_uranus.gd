class_name Uranus extends Planet

#@onready var ring_projectile_spawner: ProjectileSpawner = $RingProjectileSpawner

func _ready() -> void:
	super()
	#attack_pattern_animation_player.play("uranus_attacks/attack_pattern_00")


#func spawn_ring() -> void:
	#ring_projectile_spawner.start_spawning(.2)
	#
#func stop_spawning_ring() -> void:
	#ring_projectile_spawner.stop_spawning()
