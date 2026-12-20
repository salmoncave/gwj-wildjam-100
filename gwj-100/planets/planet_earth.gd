class_name Earth extends Planet

@onready var projectile_spawner: PatternTemplateSpawner = $PatternTemplateSpawner
@onready var pringle_projectile_spawner: PringleProjectileSpawner = $PringleProjectileSpawner

var pringle_spawner_array: Array[PringleProjectileSpawner] = []

func _ready() -> void:
	super()

func _on_signal_bus_level_started() -> void:
	
	for child in get_children():
		if child is CircleSpawner:
			var spawner := child as CircleSpawner
			spawner.added_scene.connect(_on_circle_spawner_added_scene)		
	
	start_pringle_spawners()
	attack_pattern_animation_player.play("mars/wave_attack")
	


func start_pringle_spawners() -> void:
	for spawner in pringle_spawner_array:
		spawner.enabled = true
	

func stop_pring_spawners() -> void:
	for spawner in pringle_spawner_array:
		spawner.enabled = false

func _on_circle_spawner_added_scene(scene: Node3D) -> void:
	pringle_spawner_array.append(scene)
