class_name LevelSelectButton extends Button

const FONT_COLOR_LOCKED := Color(0.065, 0.065, 0.065, 1.0)

signal planet_selected(planet_data: PlanetData)

#@export var packed_game_scene: PackedScene
@export var planet_data: PlanetData

var default_font_size: int
var hover_font_size: int
var click_font_size: int

func _ready() -> void:
	default_font_size = theme.get_font_size("font_size", "Button")
	
	hover_font_size = snappedi(default_font_size * 1.2, 8)
	click_font_size = snappedi(hover_font_size * 1.2, 8)

func _on_mouse_entered() -> void:
	if not disabled:
		add_theme_font_size_override("font_size", hover_font_size)

func _on_mouse_exited() -> void:
	if not disabled:
		remove_theme_font_size_override("font_size")

func _on_pressed() -> void:
	planet_selected.emit(planet_data)

func _on_button_down() -> void:
	add_theme_font_size_override("font_size", click_font_size)

func _on_button_up() -> void:
	remove_theme_font_size_override("font_size")
