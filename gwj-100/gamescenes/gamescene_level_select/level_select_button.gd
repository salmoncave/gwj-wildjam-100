class_name LevelSelectButton extends Button

const FONT_COLOR_LOCKED := Color(0.065, 0.065, 0.065, 1.0)

signal game_scene_selected(game_scene: PackedScene)

@export var packed_game_scene: PackedScene


func _on_mouse_entered() -> void:
	pass # Replace with function body.


func _on_mouse_exited() -> void:
	pass # Replace with function body.


func _on_pressed() -> void:
	game_scene_selected.emit(packed_game_scene)
