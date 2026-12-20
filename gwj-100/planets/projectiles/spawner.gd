class_name Spawner extends Node3D

var was_enabled_before_pause: bool = false

var enabled: bool = false:
	set(value):
		enabled = value
		_set_enabled(value)

func _ready() -> void:
	SignalBus.stagger_complete.connect(resume_spawning)
	SignalBus.stagger_taken.connect(pause_spawning)
	SignalBus.level_resumed.connect(resume_spawning)
	SignalBus.level_paused.connect(pause_spawning)
	SignalBus.level_ended.connect(
		func(_did_win: bool): 
			stop_spawning()
			visible = false
			)

func start_spawning() -> void:
	pass

func stop_spawning() -> void:
	pass

func pause_spawning() -> void:
	was_enabled_before_pause = enabled
	enabled = false
	#print(was_enabled_before_pause)

func resume_spawning() -> void:
	if was_enabled_before_pause:
		enabled = true
		was_enabled_before_pause = false

@warning_ignore("unused_parameter")
func _set_enabled(set_enabled: bool) -> void:
	pass
