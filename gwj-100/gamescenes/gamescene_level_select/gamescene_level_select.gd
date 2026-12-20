class_name GameSceneLevelSelect extends GameScene

signal planet_selected(planet_data: PlanetData)

@export var sfx_button_hover: AudioStream
@export var sfx_button_click: AudioStream

@onready var mars_button: LevelSelectButton = %MarsButton
@onready var earth_button: LevelSelectButton = %EarthButton
@onready var neptune_button: LevelSelectButton = %NeptuneButton
@onready var uranus_button: LevelSelectButton = %UranusButton
@onready var saturn_button: LevelSelectButton = %SaturnButton
@onready var jupiter_button: LevelSelectButton = %JupiterButton

@onready var v_box_container: VBoxContainer = %VBoxContainer

var level_select_buttons: Array[LevelSelectButton] = []
var all_buttons: Array[Button] = []

func _ready() -> void:
	for child in v_box_container.get_children():
		if child is Button:
			var button := child as Button
			if button is LevelSelectButton:
				var ls_button := button as LevelSelectButton
				level_select_buttons.append(ls_button)
				ls_button.planet_selected.connect(
					_planet_selected
				)
			all_buttons.append(button)
			button.mouse_entered.connect(
				func(): 
					if button.disabled:
						return
					AudioManager.spawn_sound_emitter(sfx_button_hover, null, -10.0, 1.0, 1.0)
			)
			button.pressed.connect(
				func(): AudioManager.spawn_sound_emitter(sfx_button_click, null, -20.0, 0.8, 0.8)
			)
	
	for ls_button in level_select_buttons:
		if SaveLoad.save_data.completed_levels >= ls_button.planet_data.planet_id:
			ls_button.disabled = false

func _planet_selected(planet_data: PlanetData) -> void:
	for button in level_select_buttons:
		button.disabled = true
	
	planet_selected.emit(planet_data)


func _on_button_pressed() -> void:
	SignalBus.load_game_scene.emit(HybridStateMachine.States.MAIN_MENU)
