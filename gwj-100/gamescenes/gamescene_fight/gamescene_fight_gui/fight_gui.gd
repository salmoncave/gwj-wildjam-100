class_name FightGUI extends Control

@onready var planet_name_label: RichTextLabel = %PlanetNameLabel
@onready var health_progress_bar: ProgressBar = %HealthProgressBar
@onready var stagger_progress_bar: ProgressBar = %StaggerProgressBar

func set_planet_name(name_string: String) -> void:
	planet_name_label.text = name_string

func _on_planet_current_health_changed(new_current_health: int) -> void:
	health_progress_bar.value = new_current_health

func _on_planet_max_health_changed(new_max_health: int) -> void:
	health_progress_bar.max_value = new_max_health

func _on_planet_max_stagger_health_changed(new_max_stagger_health: int) -> void:
	stagger_progress_bar.max_value = new_max_stagger_health

func _on_planet_stagger_health_changed(new_stagger_health: int) -> void:
	stagger_progress_bar.value = new_stagger_health
