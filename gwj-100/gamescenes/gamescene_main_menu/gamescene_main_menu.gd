class_name GameSceneMainMenu extends GameScene

@export var sfx_button_hover: AudioStream
@export var sfx_button_click: AudioStream

@export var buttons: Array[Button]

@onready var vfx_hit: GPUParticles3D = %VfxHit
@onready var vfx_weakpoint_destroyed: GPUParticles3D = %VfxWeakpointDestroyed
@onready var vfx_hit_2: GPUParticles3D = %VfxHit2

func _ready() -> void:
	vfx_hit.emitting = true
	vfx_hit_2.emitting = true
	vfx_weakpoint_destroyed.emitting = true
	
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
