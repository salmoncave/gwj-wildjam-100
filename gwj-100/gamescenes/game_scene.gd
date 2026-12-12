class_name GameScene extends State

@export var scene_music: AudioStream

func enter() -> void:
	if scene_music:
		pass
		#AudioManager.set_new_music_track(scene_music)

func exit() -> void:
	if scene_music:
		pass
		#AudioManager.fade
