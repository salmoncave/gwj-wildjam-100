class_name GameSceneMainMenu extends GameScene

@export var sfx_button_hover: AudioStream
@export var sfx_button_click: AudioStream

@export var buttons: Array[Button]

func _ready() -> void:
	for button in buttons:
		button.mouse_entered.connect(
			func(): AudioManager.spawn_sound_emitter(sfx_button_hover, null, -10.0, 1.0, 1.0)
		)
		button.pressed.connect(
			func(): AudioManager.spawn_sound_emitter(sfx_button_click, null, -20.0, 0.8, 0.8)
		)

func _on_play_button_pressed() -> void:
	SignalBus.load_game_scene.emit(HybridStateMachine.States.LEVEL_SELECT)

func _on_quit_button_pressed() -> void:
	get_tree().quit()
