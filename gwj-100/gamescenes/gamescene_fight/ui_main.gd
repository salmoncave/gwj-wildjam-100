class_name UIMain extends Control

@export var player: Player
@export var fight_gui: FightGUI

@export var buttons: Array[Button]
@export var sfx_button_hover: AudioStream
@export var sfx_button_click: AudioStream
@export var sfx_pause_menu_open: AudioStream
@export var sfx_pause_menu_close: AudioStream
@export var sfx_score_tick: AudioStream
@export var sfx_score_calc_complete: AudioStream

@onready var end_screen_panel_container: PanelContainer = %EndScreenPanelContainer
@onready var time_label: RichTextLabel = %TimeLabel
@onready var time_score_label: RichTextLabel = %TimeScoreLabel
@onready var hits_taken_label: RichTextLabel = %HitsTakenLabel
@onready var hit_score_label: RichTextLabel = %HitScoreLabel
@onready var staggers_taken_label: RichTextLabel = %StaggersTakenLabel
@onready var stagger_score_label: RichTextLabel = %StaggerScoreLabel
@onready var total_score_label: RichTextLabel = %TotalScoreLabel
@onready var title_text_label: RichTextLabel = %TitleTextLabel
@onready var pause_panel_container: PanelContainer = %PausePanelContainer

@onready var animation_player: AnimationPlayer = %AnimationPlayer

@onready var quit_button: Button = %QuitButton
@onready var retry_button: Button = %RetryButton
@onready var next_level_button: Button = %NextLevelButton
@onready var quit_button_pause_menu: Button = %QuitButtonPauseMenu
@onready var resume_button_pause_menu: Button = %ResumeButtonPauseMenu

var planet_data: PlanetData
var _text_tween: Tween

var base_time_score := 10000
var score_lost_per_second := 10
var score_per_stagger := 500
var base_health_score := 5000
var score_lost_on_hit := 1000

var can_pause: bool = false
var is_level_paused: bool = false

func _ready() -> void:
	_toggle_buttons_disabled(true)
	
	for button in buttons:
		button.mouse_entered.connect(
			func(): AudioManager.spawn_sound_emitter(sfx_button_hover, null, -10.0, 1.0, 1.0)
		)
		if button == resume_button_pause_menu:
			continue
		button.pressed.connect(
			func(): AudioManager.spawn_sound_emitter(sfx_button_click, null, -20.0, 1.0, 1.0)
		)
	
	SignalBus.level_ended.connect(
		_on_level_ended
	)
	SignalBus.pausing_disable_toggled.connect(
		_on_pausing_disable_toggled
	)

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		if is_level_paused:
			_resume_level()
		else:
			_pause_level()

func _pause_level() -> void:
	if not can_pause:
		return
	
	AudioManager.spawn_sound_emitter(
		sfx_pause_menu_open, null, -15.0, 1.0, 1.0
	)
	quit_button_pause_menu.disabled = false
	resume_button_pause_menu.disabled = false
	pause_panel_container.visible = true
	SignalBus.level_paused.emit()
	is_level_paused = true

func _resume_level() -> void:
	if not is_level_paused:
		return
	
	AudioManager.spawn_sound_emitter(
		sfx_pause_menu_close, null, -15.0, 1.0, 1.0
	)
	pause_panel_container.visible = false
	quit_button_pause_menu.disabled = true
	resume_button_pause_menu.disabled = true
	SignalBus.level_resumed.emit()
	is_level_paused = false

func show_end_screen_panel(did_win: bool) -> void:
	can_pause = false
	animation_player.play("float_in")
	await animation_player.animation_finished
	if did_win:
		_animate_win_screen()
	else:
		_animate_loss()

func _animate_win_screen() -> void:
	title_text_label.text = planet_data.planet_name.to_upper() + "- VICTORY"
	
	for button in buttons:
		button.disabled = false
	
	var time_taken_seconds: int = int(fight_gui.time)
	var hits_taken: int = player.max_health - player.current_health
	var staggers_taken: int = player.staggers_taken
	
	var time_score := clampi(
		base_time_score - (score_lost_per_second * time_taken_seconds), 0, base_time_score
		)
	var health_score := base_health_score - (hits_taken * score_lost_on_hit)
	var stagger_score := staggers_taken * score_per_stagger
	
	var total_score: int = stagger_score + health_score + time_score
	
	await tween_label_value(time_label, time_taken_seconds, 1.0, true).finished
	time_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
	await tween_label_value(time_score_label, time_score, 1.0).finished
	time_score_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
	await tween_label_value(hits_taken_label, hits_taken, 1.0).finished
	hits_taken_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
	await tween_label_value(hit_score_label, health_score, 1.0).finished
	hit_score_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
	await tween_label_value(staggers_taken_label, staggers_taken, 1.0).finished
	staggers_taken_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
	await tween_label_value(stagger_score_label, stagger_score, 1.0).finished
	stagger_score_label.modulate = Color(1.0, 1.0, 1.0, 1.0)
	
	tween_label_value(total_score_label, total_score, 2.5)

func _animate_loss() -> void:
	title_text_label.text = planet_data.planet_name.to_upper() + "- DEFEAT"
	retry_button.disabled = false
	quit_button.disabled = false

func tween_label_value(label: RichTextLabel, value: int, duration_seconds: float, _is_time: bool = false) -> Tween:
	var text_tween := create_tween()
	
	label.modulate = Color(1.0, 1.0, 0.0, 1.0)
	
	if _text_tween and _text_tween.is_running():
		_text_tween.kill()
	
	_set_label_value(0, label)
	var scale_duration: float = 0.35
	
	if not label.offset_transform_enabled:
		label.offset_transform_enabled = true
	
	if value > 0:
		text_tween.tween_property(label, "offset_transform_scale", Vector2.ONE * 1.25, scale_duration)
		text_tween.tween_property(label, "offset_transform_scale", Vector2.ONE, scale_duration)
		#AudioManager.spawn_sound_emitter(sfx_score_tick, null, -2.0, 0.8, 0.8)
		if _is_time:
			text_tween.tween_method(_set_timer_label_value.bind(label), 0, value, duration_seconds)
		else:
			text_tween.tween_method(_set_label_value.bind(label), 0, value, duration_seconds)
		#AudioManager.spawn_sound_emitter(sfx_score_calc_complete, null, -2.0, 1.0, 1.0)
		text_tween.tween_property(label, "offset_transform_scale", Vector2.ONE * 1.25, scale_duration)
		text_tween.tween_property(label, "offset_transform_scale", Vector2.ONE, scale_duration)
	else:
		#AudioManager.spawn_sound_emitter(sfx_score_calc_complete, null, -2.0, 1.0, 1.0)
		text_tween.tween_property(label, "offset_transform_scale", Vector2.ONE * 1.25, scale_duration)
		text_tween.tween_property(label, "offset_transform_scale", Vector2.ONE, scale_duration)
	
	return text_tween

func _toggle_buttons_disabled(toggle: bool) -> void:
	for button in buttons:
		button.disabled = toggle

func _set_label_value(value: int, label: RichTextLabel) -> void:
	label.text = str(value)

func _set_timer_label_value(value: int, label: RichTextLabel) -> void:
	var minutes := int(value / 60.0)
	var sec := int(value) % 60
	label.text = "%02d:%02d" % [minutes, sec]

func _on_level_ended(did_win: bool) -> void:
	show_end_screen_panel(did_win)

func _on_pausing_disable_toggled(is_disabled: bool) -> void:
	can_pause = !is_disabled

func _on_quit_button_pressed() -> void:
	SignalBus.load_game_scene.emit(HybridStateMachine.States.MAIN_MENU)
	SignalBus.level_quit.emit()

func _on_retry_button_pressed() -> void:
	SignalBus.request_new_planet_level.emit(planet_data)

func _on_next_level_button_pressed() -> void:
	var data = SaveLoad.get_planet_by_id(planet_data.planet_id + 1)
	if data:
		SignalBus.request_new_planet_level.emit(data)
	else:
		SignalBus.load_game_scene.emit(HybridStateMachine.States.MAIN_MENU)
	
func _on_resume_button_pause_menu_pressed() -> void:
	_resume_level()
