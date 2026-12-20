class_name Mars extends Planet


@onready var timer: Timer = $Timer
@onready var pattern_template_spawner: PatternTemplateSpawner = $PatternTemplateSpawner
@onready var pattern_template_spawner_2: PatternTemplateSpawner = $PatternTemplateSpawner2
@onready var attack_pattern_animation_player_2: AnimationPlayer = %AttackPatternAnimationPlayer2

var pringle_spawner_array: Array[PringleProjectileSpawner] = []

func _on_signal_bus_level_started() -> void:
	
	for child in get_children():
		if child is CircleSpawner:
			var spawner := child as CircleSpawner
			spawner.added_scene.connect(_on_circle_spawner_added_scene)		
	
	start_pringle_spawners()
	attack_pattern_animation_player.play("mars/wave_attack")
	attack_pattern_animation_player_2.play("mars/pattern_attack_00")
	


func start_pringle_spawners() -> void:
	for spawner in pringle_spawner_array:
		spawner.enabled = true
	

func stop_pring_spawners() -> void:
	for spawner in pringle_spawner_array:
		spawner.enabled = false
	


func pattern_spawner_toggle(toggle: bool) -> void:
	pattern_template_spawner.enabled = toggle

func pattern_spawner_2_toggle(toggle:bool) -> void:
	pattern_template_spawner_2.enabled = toggle


func _on_circle_spawner_added_scene(scene: Node3D) -> void:
	pringle_spawner_array.append(scene)


func _on_timer_timeout() -> void:
	pattern_spawner_toggle(true)
