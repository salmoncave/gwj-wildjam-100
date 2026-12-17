class_name GameSceneLevelSelect extends GameScene

signal planet_selected(planet_data: PlanetData)

@onready var mercury_button: LevelSelectButton = %MercuryButton
@onready var mars_button: LevelSelectButton = %MarsButton
@onready var venus_button: LevelSelectButton = %VenusButton
@onready var earth_button: LevelSelectButton = %EarthButton
@onready var neptune_button: LevelSelectButton = %NeptuneButton
@onready var uranus_button: LevelSelectButton = %UranusButton
@onready var saturn_button: LevelSelectButton = %SaturnButton
@onready var jupiter_button: LevelSelectButton = %JupiterButton

@onready var v_box_container: VBoxContainer = %VBoxContainer

var level_select_buttons: Array[LevelSelectButton] = []

func _ready() -> void:
	for child in v_box_container.get_children():
		if child is LevelSelectButton:
			var ls_button := child as LevelSelectButton
			level_select_buttons.append(ls_button)
			ls_button.planet_selected.connect(
				_planet_selected
			)

func _planet_selected(planet_data: PlanetData) -> void:
	for button in level_select_buttons:
		button.disabled = true
	
	planet_selected.emit(planet_data)
