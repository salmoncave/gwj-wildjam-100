extends Node

@warning_ignore_start("unused_signal")
signal spawn_initial_object_pool
signal stagger_ready
signal stagger_taken
signal stagger_complete

signal level_started
signal level_ended(did_win: bool)
signal level_quit
signal load_game_scene(state: HybridStateMachine.States)

signal level_paused
signal level_resumed

signal pausing_disable_toggled(is_disabled: bool)
signal request_new_planet_level(planet_data: PlanetData)
