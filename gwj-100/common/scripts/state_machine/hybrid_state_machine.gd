class_name HybridStateMachine extends Node

enum States {
	MAIN_MENU,
	FIGHT,
	LEVEL_SELECT,
}

@export var initial_state: States

var current_state: States
var current_game_scene: GameScene

@onready var game_scene_fight: InstancePlaceholder = %GameSceneFight
@onready var game_scene_level_select: InstancePlaceholder = %GameSceneLevelSelect
@onready var game_scene_main_menu: InstancePlaceholder = %GameSceneMainMenu

func _ready() -> void:
	#if initial_state:
	change_state(initial_state)
		#print('a')
	
	SignalBus.load_game_scene.connect(
		change_state
	)
	SignalBus.request_new_planet_level.connect(
		_force_load_game_scene_fight
	)

func change_state(new_state: States) -> void:
	exit_state()
	#spawn loading screen here
	#change music here
	enter_state(new_state)

func enter_state(state: States) -> void:
	var game_scene := _match_state_to_instance(state).create_instance() as GameScene
	if game_scene is GameSceneLevelSelect:
		var ls := game_scene as GameSceneLevelSelect
		ls.planet_selected.connect(
			_force_load_game_scene_fight
		)
	if game_scene.scene_music:
		AudioManager.set_new_music_track(
			game_scene.scene_music
		)
	else:
		AudioManager.stop_music()
	current_game_scene = game_scene
	current_state = state
	game_scene.enter()

func exit_state() -> void:
	if current_game_scene:
		current_game_scene.exit()
		current_game_scene.queue_free()
		
		current_game_scene = null

func _match_state_to_instance(state: States) -> InstancePlaceholder:
	var placeholder: InstancePlaceholder
	
	match state:
		States.MAIN_MENU:
			placeholder = game_scene_main_menu
		States.FIGHT:
			placeholder = game_scene_fight
		States.LEVEL_SELECT:
			placeholder = game_scene_level_select
	
	return placeholder

func _force_load_game_scene_fight(planet_data: PlanetData) -> void:
	game_scene_fight.planet_data = planet_data
	change_state(States.FIGHT)
