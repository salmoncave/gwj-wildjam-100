class_name Jupiter extends Planet


@onready var circle_spawner: CircleSpawner = $CircleSpawner
@onready var circle_spawner_2: CircleSpawner = $CircleSpawner2
@onready var pattern_template_spawner: PatternTemplateSpawner = $PatternTemplateSpawner
@onready var pattern_template_spawner_2: PatternTemplateSpawner = $PatternTemplateSpawner2
@onready var attack_pattern_animation_player_2: AnimationPlayer = %AttackPatternAnimationPlayer2
@onready var timer: Timer = $Timer

@export var circle_rotation: float = 1.57

var pringle_spawner_array: Array[PringleProjectileSpawner] = []

func _on_signal_bus_level_started() -> void:
	start_pringle_spawners()
	
	

func start_pringle_spawners() -> void:
	for spawner in pringle_spawner_array:
		spawner.enabled = true
	timer.start(5)

func _on_circle_spawner_added_scene(scene: Node3D) -> void:
	pringle_spawner_array.append(scene)


func _on_circle_spawner_2_added_scene(scene: Node3D) -> void:
	pringle_spawner_array.append(scene)




func pattern_spawner_toggle(toggle: bool) -> void:
	pattern_template_spawner.enabled = toggle

func pattern_2_toggle(toggle: bool) -> void:
	pattern_template_spawner_2.enabled = toggle


func _on_start_pattern_timer_timeout() -> void:
	attack_pattern_animation_player.play("jupiter/attack_pattern_00")
	attack_pattern_animation_player_2.play("jupiter/toho_storm")
