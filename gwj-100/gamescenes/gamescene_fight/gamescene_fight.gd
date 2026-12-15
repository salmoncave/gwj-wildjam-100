class_name GameSceneFight extends GameScene

@export var planet_data: PlanetData

var _num_sections: int = 4
var _section_degrees: float = 0.0
var player_current_section: int = 0

@onready var player_pivot: PlayerPivot = %PlayerPivot
@onready var fight_gui: FightGUI = %FightGUI

func _ready() -> void:
	_num_sections = planet_data.num_sections
	
	fight_gui.set_planet_name(planet_data.planet_name)
	
	_section_degrees = 360.0 / float(_num_sections)

func _physics_process(_delta: float) -> void:
	player_current_section = _get_section_id_from_pivot_rot_deg(player_pivot.rotation_degrees.y)
	#print('rotation: ', player_pivot.rotation_degrees.y)
	#print('section: ', player_current_section)
	#print('opposite section: ', _get_opposite_section_from_degrees(player_pivot.rotation_degrees.y))
	#print('opposite section: ', _get_opposite_section_from_section_id(player_current_section))
	#print('adjacent sections: ', _get_adjacent_sections(player_current_section, 2))

func _section_id_to_degrees(id: int) -> float:
	return id * _section_degrees

func _get_section_id_from_pivot_rot_deg(pivot_rotation_degrees: float) -> int:
	return floori(pivot_rotation_degrees / _section_degrees)

func _get_opposite_section_from_section_id(section_id: int) -> int:
	@warning_ignore("integer_division")
	return wrapi(section_id - _num_sections / 2, 0, _num_sections)

#func _get_opposite_section_from_degrees(pivot_rotation_degrees: float) -> int:
	#return floori(
		#wrapf(pivot_rotation_degrees + 180.0, 0.0, 360.0) / _section_degrees
		#)

func _get_adjacent_sections(section_id: int, _num_adjacent: int = 1, _include_query_section: bool = true) -> Array:
	var adjacent_sections: Array[int]
	
	for i in range(_num_adjacent):
		adjacent_sections.insert(0, wrapi(section_id - (i + 1), 0, _num_sections))
	
	if _include_query_section and not adjacent_sections.has(section_id):
		adjacent_sections.append(section_id)
	
	for i in range(_num_adjacent):
		adjacent_sections.append(wrapi(section_id + (i + 1), 0, _num_sections))
	
	return adjacent_sections
