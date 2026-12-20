class_name FightGUI extends Control

const CRITICAL_TINT := Color(1.0, 0.0, 0.0, 1.0)

var _stagger_health_tween: Tween
var _current_health_tween: Tween

@onready var planet_name_label: RichTextLabel = %PlanetNameLabel
@onready var health_progress_bar: ProgressBar = %HealthProgressBar
@onready var stagger_progress_bar: ProgressBar = %StaggerProgressBar
@onready var player_health_progress_bar: TextureProgressBar = %PlayerHealthProgressBar

@onready var black_bar_1: ColorRect = %BlackBar1
@onready var black_bar_2: ColorRect = %BlackBar2
@onready var vis_root: Control = %VisRoot
@onready var speed_line_color_rect: ColorRect = %SpeedLineColorRect
@onready var dash_progress_bar: ProgressBar = %DashProgressBar
@onready var timer_label: RichTextLabel = %TimerLabel
@onready var hp_label: RichTextLabel = %HPLabel
@onready var health_v_box_container: VBoxContainer = %HealthVBoxContainer
@onready var level_start_color_rect: ColorRect = %LevelStartColorRect

@onready var player: Player = %Player
@onready var animation_player: AnimationPlayer = %AnimationPlayer

var _speed_line_tween: Tween
var _black_bar_1_y: float
var _black_bar_2_y: float

var time: float = 0.0

var first_time_load: bool = true
var enabled: bool = false

var health_critical_tween: Tween

func _ready() -> void:
	dash_progress_bar.max_value = player.dash_cooldown_timer.wait_time
	dash_progress_bar.value = dash_progress_bar.max_value
	
	_black_bar_1_y = black_bar_1.position.y
	_black_bar_2_y = black_bar_2.position.y
	
	player.current_health_changed.connect(_on_player_current_health_changed)
	player.max_health_changed.connect(_on_player_max_health_changed)
	player.player_died.connect(_on_player_player_died)
	
	player_health_progress_bar.value = player.current_health
	player_health_progress_bar.max_value = player.max_health
	_update_health_text()
	
	SignalBus.stagger_taken.connect(
		func(): 
			enabled = false
			animation_player.play("RESET")
	)
	SignalBus.stagger_complete.connect(
		func(): 
			enabled = true
	)
	SignalBus.stagger_ready.connect(
		func(): 
			animation_player.play("button")
	)
	SignalBus.level_paused.connect(
		func(): enabled = false
	)
	SignalBus.level_resumed.connect(
		func(): enabled = true
	)
	SignalBus.level_ended.connect(
		func(_did_win: bool): 
			enabled = false
			$VisRoot/MarginContainer3/TextureRect.visible = false
			$VisRoot/MarginContainer3/TextureRect2.visible = false
	)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and first_time_load:
		if event.is_action_pressed("ui_cancel"):
			return
		level_start_color_rect.visible = false
		first_time_load = false
		enabled = true
		SignalBus.level_started.emit()
		SignalBus.pausing_disable_toggled.emit(false)

func _physics_process(_delta: float) -> void:
	if not enabled:
		return
	
	time += _delta
	
	var minutes := int(time / 60.0)
	var sec := int(time) % 60
	var msec := int((time - int(time)) * 100.0)
	
	timer_label.text = "%02d:%02d.%02d" % [minutes, sec, msec]

func toggle_planet_gui_visibility(toggle: bool, _toggle_health_only: bool = false) -> void:
	if _toggle_health_only:
		planet_name_label.self_modulate = Color(1.0, 1.0, 1.0, 0.0)
		planet_name_label.visible = toggle
		health_progress_bar.visible = toggle
	else:
		planet_name_label.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
		planet_name_label.visible = toggle
		stagger_progress_bar.visible = toggle
		health_progress_bar.visible = toggle
		timer_label.visible = toggle

func set_planet_name(name_string: String) -> void:
	planet_name_label.text = name_string

func connect_planet_signals(planet: Planet) -> void:
	planet.current_health_changed.connect(
		_on_planet_current_health_changed
	)
	planet.max_health_changed.connect(
		_on_planet_max_health_changed
	)
	planet.max_stagger_health_changed.connect(
		_on_planet_max_stagger_health_changed
	)
	planet.stagger_health_changed.connect(
		_on_planet_stagger_health_changed
	)

func _on_planet_current_health_changed(new_current_health: int) -> void:
	var diff := absi(int(health_progress_bar.value) - new_current_health)
	if diff >= 10:
		_tween_progressbar_value(health_progress_bar, new_current_health)
	else:
		health_progress_bar.value = new_current_health

func _on_planet_max_health_changed(new_max_health: int) -> void:
	health_progress_bar.max_value = new_max_health

func _on_planet_max_stagger_health_changed(new_max_stagger_health: int) -> void:
	stagger_progress_bar.max_value = new_max_stagger_health

func _on_planet_stagger_health_changed(new_stagger_health: int) -> void:
	var diff := absi(int(stagger_progress_bar.value) - new_stagger_health)
	if diff >= 10:
		_tween_progressbar_value(stagger_progress_bar, new_stagger_health)
	else:
		stagger_progress_bar.value = new_stagger_health

func tween_black_bars(tween_duration: float, _tween_in: bool = true) -> void:
	var tween := create_tween()
	var black_bar_1_y = 0.0 if _tween_in else _black_bar_1_y
	var black_bar_2_y = black_bar_2.position.y - black_bar_2.size.y if _tween_in else _black_bar_2_y
	
	#tween.set_parallel(true)
	tween.tween_property(
		black_bar_1, "position:y", black_bar_1_y, tween_duration
		)
	tween.parallel().tween_property(
		black_bar_2, "position:y", black_bar_2_y, tween_duration
		)

func toggle_grey_out_dash_indicator(toggle: bool) -> void:
	if toggle:
		dash_progress_bar.modulate = Color(0.119, 0.119, 0.119, 1.0)
	else:
		dash_progress_bar.modulate = Color.WHITE

func tween_temporary_speed_lines(fade_duration: float, _is_tween_in: bool = true, _hide_after: bool = true) -> void:
	var starting_mask_size := 0.5
	var ending_mask_size := 0.1
	
	if _speed_line_tween and _speed_line_tween.is_running():
		_speed_line_tween.stop()
	
	_speed_line_tween = create_tween()
	
	if _is_tween_in:
		_set_speed_line_mask_size(starting_mask_size)
	else:
		_set_speed_line_mask_size(ending_mask_size)
	
	speed_line_color_rect.visible = true
	
	if _is_tween_in:
		_speed_line_tween.tween_method(
			_set_speed_line_mask_size, starting_mask_size, ending_mask_size, fade_duration
			)
	else:
		_speed_line_tween.tween_method(
			_set_speed_line_mask_size, ending_mask_size, starting_mask_size, fade_duration
			)
	
	if _hide_after:
		await _speed_line_tween.finished
		speed_line_color_rect.visible = false

func _set_speed_line_mask_size(new_mask_size: float) -> void:
	speed_line_color_rect.material.set_shader_parameter('mask_size', new_mask_size)

func _tween_progressbar_value(progress_bar: ProgressBar, new_value: float) -> void:
	var tween_duration := 0.5
	var tween: Tween
	
	match progress_bar:
		health_progress_bar:
			tween = _current_health_tween
		stagger_progress_bar:
			tween = _stagger_health_tween
	
	if tween and tween.is_running():
		tween.stop()
	
	tween = create_tween()
	tween.tween_property(
		progress_bar, "value", new_value, tween_duration
	)

func _tween_critical_health_indicator() -> void:
	var tween_duration: float = 0.25
	health_critical_tween = create_tween()
	
	health_critical_tween.set_loops()
	health_critical_tween.tween_property(
		health_v_box_container, "modulate", CRITICAL_TINT, tween_duration
	)
	health_critical_tween.tween_property(
		health_v_box_container, "modulate", Color.WHITE, tween_duration
	)

func _on_player_player_died() -> void:
	if health_critical_tween and health_critical_tween.is_running():
		health_critical_tween.kill()
		health_v_box_container.modulate = CRITICAL_TINT

func _on_player_current_health_changed(new_health: int) -> void:
	player_health_progress_bar.value = new_health
	_update_health_text()
	if new_health == 1:
		_tween_critical_health_indicator()

func _on_player_max_health_changed(new_max_health: int) -> void:
	player_health_progress_bar.max_value = new_max_health

func _update_health_text() -> void:
	hp_label.text = (
		"HP: " + str(int(player_health_progress_bar.value)) + "/" +
		str(int(player_health_progress_bar.max_value))
		)
