class_name Jupiter extends Planet


@onready var circle_spawner: CircleSpawner = $CircleSpawner
@onready var circle_spawner_2: CircleSpawner = $CircleSpawner2
@onready var pattern_template_spawner: PatternTemplateSpawner = $PatternTemplateSpawner
@onready var pattern_template_spawner_2: PatternTemplateSpawner = $PatternTemplateSpawner2

var pringle_spawner_array: Array[PringleProjectileSpawner] = []

func _on_signal_bus_level_started() -> void:
	pass
	


func _on_circle_spawner_added_scene(scene: Node3D) -> void:
		pringle_spawner_array.append(scene)


func _on_circle_spawner_2_added_scene(scene: Node3D) -> void:
	pringle_spawner_array.append(scene)

func start_pringle_spawners() -> void:
	for spawner in pringle_spawner_array:
		spawner.start_spawning()
