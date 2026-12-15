class_name FightGUI extends Control

@onready var planet_name_label: RichTextLabel = %PlanetNameLabel
@onready var health_progress_bar: ProgressBar = %HealthProgressBar
@onready var stagger_progress_bar: ProgressBar = %StaggerProgressBar

@onready var black_bar_1: ColorRect = %BlackBar1
@onready var black_bar_2: ColorRect = %BlackBar2
@onready var vis_root: Control = %VisRoot
@onready var speed_line_color_rect: ColorRect = %SpeedLineColorRect

var _speed_line_tween: Tween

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

func tween_black_bars(tween_duration: float, on_screen_duration: float) -> void:
	var tween := create_tween()
	
	#tween.set_parallel(true)
	tween.tween_property(
		black_bar_1, "position:y", 0.0, tween_duration
		)
	tween.parallel().tween_property(
		black_bar_2, "position:y", black_bar_2.position.y - black_bar_2.size.y, tween_duration
		)
	

func tween_temporary_speed_lines(on_screen_duration: float, fade_in_duration: float, fade_out_duration: float) -> void:
	var starting_mask_size := 0.5
	var ending_mask_size := 0.1
	
	if _speed_line_tween and _speed_line_tween.is_running():
		_speed_line_tween.stop()
	
	_speed_line_tween = create_tween()
	
	_set_speed_line_mask_size(starting_mask_size)
	
	speed_line_color_rect.visible = true
	
	_speed_line_tween.tween_method(
		_set_speed_line_mask_size, starting_mask_size, ending_mask_size, fade_in_duration
		)
	
	_speed_line_tween.tween_method(
		_set_speed_line_mask_size, ending_mask_size, starting_mask_size, fade_out_duration
		).set_delay(on_screen_duration)
	
	await _speed_line_tween.finished
	speed_line_color_rect.visible = false

func _set_speed_line_mask_size(new_mask_size: float) -> void:
	speed_line_color_rect.material.set_shader_parameter('mask_size', new_mask_size)
