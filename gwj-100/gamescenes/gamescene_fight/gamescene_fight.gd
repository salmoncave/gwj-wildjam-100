class_name GameSceneFight extends GameScene

@export var ambience_sound: AudioStream
@export var planet_data: PlanetData = null

var _num_sections: int = 4
var _section_degrees: float = 0.0
var player_current_section: int = 0

@onready var player_pivot: PlayerPivot = %PlayerPivot
@onready var fight_gui: FightGUI = %FightGUI
@onready var player: Player = %Player
#@onready var planet_instance: InstancePlaceholder = %Planet
@onready var ui_main: UIMain = %UIMain

func _ready() -> void:
	#print(scene_music)
	player.planet = _spawn_planet(planet_data)
	AudioManager.set_new_ambient_track(ambience_sound)
	
	SignalBus.level_ended.connect(
		_level_ended
	)

func _physics_process(_delta: float) -> void:
	player_current_section = _get_section_id_from_pivot_rot_deg(player_pivot.rotation_degrees.y)
	#print('rotation: ', player_pivot.rotation_degrees.y)
	#print('section: ', player_current_section)
	#print('opposite section: ', _get_opposite_section_from_degrees(player_pivot.rotation_degrees.y))
	#print('opposite section: ', _get_opposite_section_from_section_id(player_current_section))
	#print('adjacent sections: ', _get_adjacent_sections(player_current_section, 2))

func _spawn_planet(load_planet_data: PlanetData) -> Planet:
	#var spawned_planet := planet_instance.create_instance(true, load_planet_data.planet_packed_scene) as Planet
	var spawned_planet := load_planet_data.planet_packed_scene.instantiate() as Planet
	add_child(spawned_planet)
	
	_num_sections = planet_data.num_sections
	
	fight_gui.set_planet_name(planet_data.planet_name)
	fight_gui.connect_planet_signals(spawned_planet)
	
	_section_degrees = 360.0 / float(_num_sections)
	ui_main.planet_data = load_planet_data
	
	_set_player_parameters(load_planet_data)
	player.load_player_movement()
	player_pivot.rotation_degrees.y = load_planet_data.player_custom_spawn_rot_y
	
	spawned_planet.stagger_reached.connect(
		player._on_planet_stagger_reached
	)
	SignalBus.level_started.connect(
		spawned_planet._on_signal_bus_level_started
	)
	SignalBus.stagger_taken.connect(
		spawned_planet.attack_pattern_animation_player.pause
	)
	SignalBus.stagger_complete.connect(
		spawned_planet.attack_pattern_animation_player.play
	)
	SignalBus.level_paused.connect(
		spawned_planet.attack_pattern_animation_player.pause
	)
	SignalBus.level_resumed.connect(
		spawned_planet.attack_pattern_animation_player.play
	)
	
	RenderingServer.global_shader_parameter_set("far_distance", player_pivot.pivot_dist_meters * 2.25)
	
	return spawned_planet

func _set_player_parameters(pd: PlanetData) -> void:
	player.projectile_speed = pd.player_projectile_speed
	player_pivot.pivot_dist_meters = planet_data.player_pivot_dist_meters
	player.move_speed_dash_multiplier = pd.player_move_speed_dash_multiplier
	player.move_speed = pd.player_move_speed_meters
	player.rotation_speed_dash_multiplier = pd.player_rotation_speed_dash_multiplier
	player._speed_rotation_degrees = pd.player_speed_rotation_degrees
	player.y_clamp_ud_meters = pd.player_y_clamp

func _section_id_to_degrees(id: int) -> float:
	return id * _section_degrees

func _get_section_id_from_pivot_rot_deg(pivot_rotation_degrees: float) -> int:
	return floori(pivot_rotation_degrees / _section_degrees)

func _get_opposite_section_from_section_id(section_id: int) -> int:
	@warning_ignore("integer_division")
	return wrapi(section_id - _num_sections / 2, 0, _num_sections)

func _level_ended(_did_win: bool) -> void:
	if SaveLoad.save_data.completed_levels <= planet_data.planet_id:
		SaveLoad.save_data.completed_levels = planet_data.planet_id + 1
		SaveLoad.save()

#func _get_opposite_section_from_degrees(pivot_rotation_degrees: float) -> int:
	#return floori(
		#wrapf(pivot_rotation_degrees + 180.0, 0.0, 360.0) / _section_degrees
		#)

func _get_adjacent_sections(section_id: int, _num_adjacent: int = 1, _include_query_section: bool = true) -> Array:
	var adjacent_sections: Array[int]
	
	for i in range(_num_adjacent):
		adjacent_sections.insert(0, wrapi(section_id - (i + 1), 0, _num_sections))
	
	if _include_query_section and not adjacent_sections.has(section_id):
		adjacent_sections.append(section_id)
	
	for i in range(_num_adjacent):
		adjacent_sections.append(wrapi(section_id + (i + 1), 0, _num_sections))
	
	return adjacent_sections
